package io.github.kvth.githeft

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.SimpleTimeZone
import java.util.TimeZone

/**
 * A note's reminder, front matter "remind: 2026-12-24 09:00 every week",
 * as the Go core reads it (service.NoteReminder).
 */
class Reminder(val json: JSONObject) {
    val id: String = json.getString("id")
    val notebook: String = json.optString("notebook")
    val path: String = json.optString("path")
    val title: String = json.optString("title")
    val excerpt: String = json.optString("excerpt")
    val notebookName: String = json.optString("notebookName")
    private val year = json.getInt("year")
    private val month = json.getInt("month")
    private val day = json.getInt("day")
    private val hour = json.getInt("hour")
    private val minute = json.getInt("minute")
    private val zone: TimeZone =
        if (json.optBoolean("hasZone")) SimpleTimeZone(json.optInt("zone") * 1000, "UTC") else TimeZone.getDefault()
    private val every = json.optInt("every")
    private val unit = json.optString("unit")
    private val weekdays = json.optBoolean("weekdays")

    /** The [k]th time, counted from the date itself, so a month from the 31st stays on the 31st where it can. */
    private fun at(k: Long): Long {
        val c = Calendar.getInstance(zone)
        c.clear()
        c.set(year, month - 1, day, hour, minute, 0)
        val n = (k * every).toInt()
        when (unit) {
            "minute" -> c.add(Calendar.MINUTE, n)
            "hour" -> c.add(Calendar.HOUR_OF_DAY, n)
            "day" -> c.add(Calendar.DAY_OF_MONTH, n)
            "week" -> c.add(Calendar.DAY_OF_MONTH, 7 * n)
            "month" -> c.add(Calendar.MONTH, n)
            "year" -> c.add(Calendar.YEAR, n)
        }
        return c.timeInMillis
    }

    private fun skipped(time: Long): Boolean {
        if (!weekdays) return false
        val c = Calendar.getInstance(zone).apply { timeInMillis = time }
        val d = c.get(Calendar.DAY_OF_WEEK)
        return d == Calendar.SATURDAY || d == Calendar.SUNDAY
    }

    /** The first time after [after], or null when there is none. */
    fun next(after: Long): Long? {
        val start = at(0)
        if (every <= 0 || unit.isEmpty()) return if (start > after) start else null
        val step = when (unit) {
            "minute" -> 60_000L
            "hour" -> 3_600_000L
            "day" -> 86_400_000L
            "week" -> 7 * 86_400_000L
            "month" -> 31 * 86_400_000L
            else -> 366 * 86_400_000L
        } * every
        // Months and years are shorter than the step and days may lose an
        // hour, so start a little early and go forward.
        var k = if (after <= start) 0L else maxOf(0L, (after - start) / step - 2)
        while (true) {
            val t = at(k)
            if (t > after && !skipped(t)) return t
            k++
        }
    }

    /** Whether the reminder rings at [time]. */
    fun ringsAt(time: Long): Boolean = next(time - 1) == time
}

/**
 * Rings the notes' reminders with alarms. The list comes from the Go core
 * and is kept, along with the time each one is set for, so the alarms can
 * be set again after a restart without it, and an alarm that a restart
 * swallowed still rings.
 */
object Reminders {
    private const val TAG = "Githeft"
    private const val PREFS = "githeft_reminders"
    private const val CHANNEL = "reminders"
    const val ACTION_RING = "io.github.kvth.githeft.REMIND"
    const val ACTION_OPEN = "io.github.kvth.githeft.OPEN_NOTE"

    /** Reads the reminders from the notebooks and sets their alarms; returns how many there are. */
    fun refresh(context: Context): Int {
        val out = GitheftNative.reminders(context.filesDir.path)
        if (out.startsWith("error:")) {
            Log.w(TAG, "reminders: $out")
            return -1
        }
        val list = JSONArray(out)
        schedule(context, list)
        return list.length()
    }

    /** Sets the alarms again from the kept list, e.g. after a restart. */
    fun reschedule(context: Context) {
        val stored = prefs(context).getString("list", null) ?: return
        schedule(context, JSONArray(stored))
    }

    @Synchronized
    private fun schedule(context: Context, list: JSONArray) {
        val prefs = prefs(context)
        val pending = JSONObject(prefs.getString("pending", "{}") ?: "{}")
        val now = System.currentTimeMillis()
        val next = JSONObject()
        val reminders = (0 until list.length()).map { Reminder(list.getJSONObject(it)) }
        for (r in reminders) {
            // Due while the device was off, or the alarm is late.
            val was = pending.optLong(r.id, 0L)
            if (was in 1..now && r.ringsAt(was)) notify(context, r)
            val time = r.next(now) ?: continue
            next.put(r.id, time)
            setAlarm(context, r.id, time)
        }
        // Alarms of reminders that are gone.
        for (id in pending.keys()) {
            if (!next.has(id)) cancelAlarm(context, id)
        }
        prefs.edit().putString("list", list.toString()).putString("pending", next.toString()).apply()
    }

    /** An alarm went off: rings, unless the reminder changed meanwhile, and sets the next one. */
    @Synchronized
    fun ring(context: Context, id: String, time: Long) {
        val prefs = prefs(context)
        val pending = JSONObject(prefs.getString("pending", "{}") ?: "{}")
        if (pending.optLong(id, 0L) != time) return
        val list = JSONArray(prefs.getString("list", "[]") ?: "[]")
        val r = (0 until list.length()).map { Reminder(list.getJSONObject(it)) }.firstOrNull { it.id == id }
        if (r == null) {
            pending.remove(id)
        } else {
            notify(context, r)
            val next = r.next(maxOf(time, System.currentTimeMillis()))
            if (next == null) {
                pending.remove(id)
            } else {
                pending.put(id, next)
                setAlarm(context, id, next)
            }
        }
        prefs.edit().putString("pending", pending.toString()).apply()
    }

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun alarmIntent(context: Context, id: String, time: Long?): PendingIntent? {
        val intent = Intent(context, ReminderReceiver::class.java).apply {
            action = ACTION_RING
            // One alarm per reminder: the data tells them apart.
            data = Uri.fromParts("githeft-reminder", id, null)
            if (time != null) {
                putExtra("id", id)
                putExtra("time", time)
            }
        }
        val flags = PendingIntent.FLAG_IMMUTABLE or
            if (time == null) PendingIntent.FLAG_NO_CREATE else PendingIntent.FLAG_UPDATE_CURRENT
        return PendingIntent.getBroadcast(context, 0, intent, flags)
    }

    private fun setAlarm(context: Context, id: String, time: Long) {
        val am = context.getSystemService(AlarmManager::class.java)
        val pi = alarmIntent(context, id, time) ?: return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || am.canScheduleExactAlarms()) {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, pi)
        } else {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, pi)
        }
    }

    private fun cancelAlarm(context: Context, id: String) {
        val pi = alarmIntent(context, id, null) ?: return
        context.getSystemService(AlarmManager::class.java).cancel(pi)
        pi.cancel()
    }

    private fun notify(context: Context, r: Reminder) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            Log.w(TAG, "reminder ${r.id}: notifications are not allowed")
            return
        }
        val nm = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && nm.getNotificationChannel(CHANNEL) == null) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "Reminders", NotificationManager.IMPORTANCE_HIGH).apply {
                    description = "Notes whose reminder is due"
                },
            )
        }
        val open = Intent(context, MainActivity::class.java).apply {
            action = ACTION_OPEN
            data = Uri.fromParts("githeft-note", r.id, null)
            putExtra("notebook", r.notebook)
            putExtra("path", r.path)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val notification = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(r.title)
            .setContentText(r.excerpt)
            .setStyle(NotificationCompat.BigTextStyle().bigText(r.excerpt))
            .setSubText(r.notebookName)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT))
            .build()
        NotificationManagerCompat.from(context).notify(r.id, 1, notification)
    }
}

/** An alarm of a reminder. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Reminders.ACTION_RING) return
        val id = intent.getStringExtra("id") ?: return
        Reminders.ring(context, id, intent.getLongExtra("time", 0L))
    }
}

/** Alarms are gone after a restart or an update, and the clock may have changed: sets them again. */
class RescheduleReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
            -> Reminders.reschedule(context)
        }
    }
}
