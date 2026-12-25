package io.github.kvth.githeft

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.os.Build
import android.util.Log
import java.io.File

/**
 * Voice notes: records the microphone into an AAC file in the cache, and
 * plays one audio file at a time. Dart asks for the state as it shows it.
 */
object Audio {
    private const val TAG = "Githeft"

    private var recorder: MediaRecorder? = null
    private var recording: File? = null
    private var player: MediaPlayer? = null
    private var prepared = false
    private var finished = false

    /** Starts recording; false when the microphone cannot be used. */
    fun startRecording(context: Context): Boolean {
        cancelRecording()
        val dir = File(context.cacheDir, "recordings").apply { mkdirs() }
        dir.listFiles()?.forEach { it.delete() }
        val file = File(dir, "voice.m4a")
        @Suppress("DEPRECATION")
        val r = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) MediaRecorder(context) else MediaRecorder()
        return try {
            r.setAudioSource(MediaRecorder.AudioSource.MIC)
            r.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            r.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            r.setAudioChannels(1)
            r.setAudioSamplingRate(44100)
            r.setAudioEncodingBitRate(64000)
            r.setOutputFile(file.path)
            r.prepare()
            r.start()
            recorder = r
            recording = file
            true
        } catch (e: Exception) {
            Log.w(TAG, "recording: $e")
            r.release()
            false
        }
    }

    /** How loud it is now, from 0 to 1. */
    fun level(): Double {
        val r = recorder ?: return 0.0
        return try {
            (r.maxAmplitude / 32767.0).coerceIn(0.0, 1.0)
        } catch (e: Exception) {
            0.0
        }
    }

    /** Stops recording; the recorded file, or null when nothing was recorded. */
    fun stopRecording(): String? {
        val r = recorder ?: return null
        recorder = null
        val file = recording
        recording = null
        return try {
            r.stop()
            file?.path
        } catch (e: Exception) {
            // Stopped right after starting: no audio at all.
            Log.w(TAG, "recording: $e")
            file?.delete()
            null
        } finally {
            r.release()
        }
    }

    fun cancelRecording() {
        stopRecording()?.let { File(it).delete() }
    }

    /** Plays the file at [path] from the start. */
    fun play(path: String): Boolean {
        stop()
        val p = MediaPlayer()
        return try {
            p.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build(),
            )
            p.setDataSource(path)
            p.setOnCompletionListener { finished = true }
            p.prepare()
            p.start()
            player = p
            prepared = true
            finished = false
            true
        } catch (e: Exception) {
            Log.w(TAG, "playing: $e")
            p.release()
            false
        }
    }

    fun pause() {
        player?.takeIf { prepared && it.isPlaying }?.pause()
    }

    fun resume() {
        val p = player ?: return
        if (!prepared) return
        finished = false
        p.start()
    }

    fun seek(ms: Int) {
        val p = player ?: return
        if (!prepared) return
        finished = false
        p.seekTo(ms)
    }

    fun stop() {
        player?.release()
        player = null
        prepared = false
        finished = false
    }

    /** Position and length in milliseconds, whether it plays and whether it played to the end. */
    fun state(): Map<String, Any> {
        val p = player
        if (p == null || !prepared) return mapOf("position" to 0, "duration" to 0, "playing" to false, "finished" to false)
        return mapOf(
            "position" to p.currentPosition,
            "duration" to p.duration,
            "playing" to p.isPlaying,
            "finished" to finished,
        )
    }
}
