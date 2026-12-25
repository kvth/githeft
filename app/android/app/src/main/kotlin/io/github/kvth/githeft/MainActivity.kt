package io.github.kvth.githeft

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.print.PrintAttributes
import android.print.PrintManager
import android.provider.OpenableColumns
import android.provider.Settings
import android.util.Log
import android.webkit.MimeTypeMap
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * The Flutter activity plus what Flutter has no API for: text and images
 * shared from and to other apps, files opened in other apps, the
 * background sync job and access to shared storage, files on the clipboard,
 * printing, the reminders' alarms and notifications, recording and playing
 * voice notes, and new notes asked for from the launcher's shortcuts, the
 * Quick Settings tile and the home screen widget. Dart reaches it over the
 * "githeft/platform" channel.
 */
class MainActivity : FlutterActivity() {
    private companion object {
        const val REQUEST_MICROPHONE = 3
    }

    private var channel: MethodChannel? = null
    private var pendingShare: Map<String, Any?>? = null

    /** The note of a reminder tapped before Dart was listening. */
    private var pendingOpen: Map<String, String>? = null

    /** A new note asked for from a shortcut, the tile or the widget before Dart was listening. */
    private var pendingNew: String? = null

    /**
     * Dart takes shares and notes now. Before, the channel may exist while
     * Dart does not run yet, as when Android brings the activity back after
     * the app was killed and hands it the intent right away.
     */
    private var dartListens = false

    /** Asked for notifications in this run already. */
    private var askedNotifications = false

    /** The page being printed; printing fails when it is collected early. */
    private var printView: WebView? = null

    /** A recording that starts once the microphone is allowed. */
    private var pendingRecord: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) {
            pendingShare = readShare(intent)
            pendingOpen = readOpen(intent)
            pendingNew = QuickCapture.kindOf(intent)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val ch = channel?.takeIf { dartListens }
        QuickCapture.kindOf(intent)?.let { kind ->
            if (ch != null) ch.invokeMethod("newNote", mapOf("kind" to kind)) else pendingNew = kind
            return
        }
        readOpen(intent)?.let { open ->
            if (ch != null) ch.invokeMethod("openNote", open) else pendingOpen = open
            return
        }
        val share = readShare(intent) ?: return
        if (ch != null) ch.invokeMethod("shared", share) else pendingShare = share
    }

    /** The note a reminder's notification opens. */
    private fun readOpen(intent: Intent?): Map<String, String>? {
        if (intent?.action != Reminders.ACTION_OPEN) return null
        val notebook = intent.getStringExtra("notebook") ?: return null
        val path = intent.getStringExtra("path") ?: return null
        return mapOf("notebook" to notebook, "path" to path)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "githeft/platform")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeShare" -> {
                    dartListens = true
                    result.success(pendingShare)
                    pendingShare = null
                }
                "takeOpenNote" -> {
                    dartListens = true
                    result.success(pendingOpen)
                    pendingOpen = null
                }
                "takeNewNote" -> {
                    dartListens = true
                    result.success(pendingNew)
                    pendingNew = null
                }
                "refreshReminders" -> {
                    // Reading every note takes a moment.
                    Thread {
                        val count = try {
                            Reminders.refresh(applicationContext)
                        } catch (e: Exception) {
                            Log.w("Githeft", "reminders: $e")
                            -1
                        }
                        runOnUiThread {
                            if (count > 0) askForNotifications()
                            result.success(count)
                        }
                    }.start()
                }
                "askForNotifications" -> {
                    askedNotifications = false
                    askForNotifications()
                    result.success(null)
                }
                "scheduleSync" -> {
                    SyncWorker.schedule(applicationContext, call.argument<Int>("minutes") ?: 0)
                    result.success(null)
                }
                "hasAllFilesAccess" -> result.success(hasAllFilesAccess())
                "requestAllFilesAccess" -> {
                    requestAllFilesAccess()
                    result.success(null)
                }
                "sharedStorageDir" -> result.success(Environment.getExternalStorageDirectory().path)
                "shareText" -> {
                    val send = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_SUBJECT, call.argument<String>("subject"))
                        putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                    }
                    startActivity(Intent.createChooser(send, null))
                    result.success(null)
                }
                "openFile", "shareFile" -> {
                    val name = call.argument<String>("name") ?: "file"
                    val data = call.argument<ByteArray>("data") ?: ByteArray(0)
                    result.success(openFile(name, data, call.argument<String>("mimeType") ?: "", call.method == "shareFile"))
                }
                "clipboardFiles" -> result.success(clipboardFiles())
                "recordStart" -> {
                    if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
                        result.success(Audio.startRecording(this))
                    } else {
                        pendingRecord?.success(false)
                        pendingRecord = result
                        requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQUEST_MICROPHONE)
                    }
                }
                "recordLevel" -> result.success(Audio.level())
                "recordStop" -> result.success(Audio.stopRecording())
                "recordCancel" -> {
                    Audio.cancelRecording()
                    result.success(null)
                }
                "audioPlay" -> result.success(Audio.play(call.argument<String>("path") ?: ""))
                "audioPause" -> {
                    Audio.pause()
                    result.success(null)
                }
                "audioResume" -> {
                    Audio.resume()
                    result.success(null)
                }
                "audioSeek" -> {
                    Audio.seek(call.argument<Int>("ms") ?: 0)
                    result.success(null)
                }
                "audioStop" -> {
                    Audio.stop()
                    result.success(null)
                }
                "audioState" -> result.success(Audio.state())
                "printHtml" -> {
                    printHtml(call.argument<String>("html") ?: "", call.argument<String>("title") ?: "Note")
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_MICROPHONE) return
        val result = pendingRecord ?: return
        pendingRecord = null
        val granted = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        result.success(granted && Audio.startRecording(this))
    }

    override fun onDestroy() {
        if (isFinishing) {
            Audio.cancelRecording()
            Audio.stop()
        }
        super.onDestroy()
    }

    /**
     * Opens a file of the notebook in the app the user picks, or shares it.
     * The other app reads a copy in the cache, so the notebook's own files
     * stay private. False when no app takes it.
     */
    private fun openFile(name: String, data: ByteArray, mimeType: String, share: Boolean): Boolean {
        val root = File(cacheDir, "open")
        // Copies from earlier days are no longer read.
        val old = System.currentTimeMillis() - 24 * 60 * 60 * 1000
        root.listFiles()?.filter { it.lastModified() < old }?.forEach { it.deleteRecursively() }
        val dir = File(root, System.currentTimeMillis().toString()).apply { mkdirs() }
        val file = File(dir, name.replace('/', '_'))
        file.writeBytes(data)
        val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
        val type = mimeType.ifEmpty {
            MimeTypeMap.getSingleton().getMimeTypeFromExtension(file.extension.lowercase()) ?: "application/octet-stream"
        }
        val intent = if (share) {
            val send = Intent(Intent.ACTION_SEND).apply {
                setType(type)
                putExtra(Intent.EXTRA_STREAM, uri)
                clipData = ClipData.newRawUri(name, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            Intent.createChooser(send, null)
        } else {
            Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, type)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
        }
        return try {
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    /** Copies of the files (images, mostly) on the clipboard, in the cache. */
    private fun clipboardFiles(): List<String> {
        val clip = (getSystemService(CLIPBOARD_SERVICE) as ClipboardManager).primaryClip ?: return emptyList()
        val dir = File(cacheDir, "shared").apply { mkdirs() }
        return (0 until clip.itemCount).mapNotNull { i -> clip.getItemAt(i).uri?.let { copyToCache(it, dir, i) } }
    }

    /** Opens the print dialog for a web page, where it can be saved as PDF. */
    private fun printHtml(html: String, title: String) {
        val view = WebView(this)
        view.settings.javaScriptEnabled = true
        view.webViewClient = object : WebViewClient() {
            override fun onPageFinished(v: WebView, url: String?) {
                val manager = getSystemService(PRINT_SERVICE) as PrintManager
                manager.print(title, v.createPrintDocumentAdapter(title), PrintAttributes.Builder().build())
            }
        }
        view.loadDataWithBaseURL("https://localhost/", html, "text/html", "utf-8", null)
        printView = view
    }

    /**
     * Asks once a run for the permission to show notifications, which
     * Android 13 wants before reminders can ring.
     */
    private fun askForNotifications() {
        if (askedNotifications || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return
        askedNotifications = true
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 2)
    }

    private fun hasAllFilesAccess(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Environment.isExternalStorageManager()
        } else {
            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED
        }

    private fun requestAllFilesAccess() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val intent = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION, Uri.parse("package:$packageName"))
            try {
                startActivity(intent)
            } catch (e: Exception) {
                startActivity(Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION))
            }
        } else {
            requestPermissions(
                arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE, Manifest.permission.WRITE_EXTERNAL_STORAGE),
                1,
            )
        }
    }

    /** Text, subject and copies of the shared files, or null for other intents. */
    private fun readShare(intent: Intent?): Map<String, Any?>? {
        if (intent == null) return null
        val action = intent.action
        if (action != Intent.ACTION_SEND && action != Intent.ACTION_SEND_MULTIPLE) return null
        val uris = mutableListOf<Uri>()
        @Suppress("DEPRECATION")
        if (action == Intent.ACTION_SEND) {
            intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)?.let { uris.add(it) }
        } else {
            intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)?.let { uris.addAll(it) }
        }
        val dir = File(cacheDir, "shared").apply { mkdirs() }
        val files = uris.mapIndexedNotNull { i, uri -> copyToCache(uri, dir, i) }
        return mapOf(
            "text" to intent.getStringExtra(Intent.EXTRA_TEXT),
            "subject" to intent.getStringExtra(Intent.EXTRA_SUBJECT),
            "files" to files,
        )
    }

    /** Copies a shared file into the cache, since its URI is only readable now. */
    private fun copyToCache(uri: Uri, dir: File, index: Int): String? = try {
        var name = "shared-$index"
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
            if (c.moveToFirst() && !c.isNull(0)) name = c.getString(0)
        }
        val out = File(dir, "${System.currentTimeMillis()}-$index-${name.replace('/', '_')}")
        contentResolver.openInputStream(uri)?.use { input -> out.outputStream().use { input.copyTo(it) } }
        out.path
    } catch (e: Exception) {
        null
    }
}
