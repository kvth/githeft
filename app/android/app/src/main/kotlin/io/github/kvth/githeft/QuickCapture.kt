package io.github.kvth.githeft

import android.annotation.SuppressLint
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.service.quicksettings.TileService
import android.widget.RemoteViews

/**
 * Starting a new note from outside the app: the launcher's shortcuts, a
 * Quick Settings tile and a home screen widget open the app with a new
 * note, checklist, journal entry or voice note in the notebook open last.
 */
object QuickCapture {
    const val ACTION_NEW = "io.github.kvth.githeft.NEW_NOTE"
    const val EXTRA_KIND = "kind"

    /** What the app makes: note, checklist, journal or voice. */
    val kinds = listOf("note", "checklist", "journal", "voice")

    fun intent(context: Context, kind: String): Intent =
        Intent(context, MainActivity::class.java).apply {
            action = ACTION_NEW
            // One pending intent per kind: the data tells them apart.
            data = Uri.fromParts("githeft-new", kind, null)
            putExtra(EXTRA_KIND, kind)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }

    fun pendingIntent(context: Context, kind: String): PendingIntent =
        PendingIntent.getActivity(
            context,
            kinds.indexOf(kind),
            intent(context, kind),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    /** The kind of note an intent asks for, or null for other intents. */
    fun kindOf(intent: Intent?): String? {
        if (intent?.action != ACTION_NEW) return null
        return intent.getStringExtra(EXTRA_KIND)?.takeIf { it in kinds } ?: "note"
    }
}

/** The Quick Settings tile: a new note. */
class NewNoteTileService : TileService() {
    override fun onClick() {
        super.onClick()
        if (isLocked) unlockAndRun { open() } else open()
    }

    @SuppressLint("StartActivityAndCollapseDeprecated")
    private fun open() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(QuickCapture.pendingIntent(this, "note"))
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(QuickCapture.intent(this, "note"))
        }
    }
}

/** The home screen widget: buttons for a new note of each kind. */
class QuickNoteWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = RemoteViews(context.packageName, R.layout.widget_quick_note).apply {
            setOnClickPendingIntent(R.id.widget_note, QuickCapture.pendingIntent(context, "note"))
            setOnClickPendingIntent(R.id.widget_checklist, QuickCapture.pendingIntent(context, "checklist"))
            setOnClickPendingIntent(R.id.widget_journal, QuickCapture.pendingIntent(context, "journal"))
            setOnClickPendingIntent(R.id.widget_voice, QuickCapture.pendingIntent(context, "voice"))
        }
        for (id in ids) manager.updateAppWidget(id, views)
    }
}
