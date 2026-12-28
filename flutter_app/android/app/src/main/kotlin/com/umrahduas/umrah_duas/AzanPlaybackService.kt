package com.umrahduas.umrah_duas

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import java.io.File

/**
 * Foreground media playback service for full offline Azan recitation.
 * Plays one of the 5 bundled Muadhin MP3s from flutter_assets/assets/audio/azan/
 * and presents a high-priority localized notification with an instant Stop button.
 */
class AzanPlaybackService : Service() {

    companion object {
        const val ACTION_PLAY = "com.umrahduas.umrah_duas.AZAN_PLAY"
        const val ACTION_STOP = "com.umrahduas.umrah_duas.AZAN_STOP"
        const val EXTRA_PRAYER_INDEX = "prayer_index"
        const val EXTRA_MUADHIN_ID = "muadhin_id"
        const val EXTRA_IS_TEST = "is_test"

        private const val CHANNEL_ID = "rafik_azan_playback"
        private const val NOTIF_ID = 305

        private val VALID_MUADHINS = setOf("makkah", "madinah", "alafasy", "abdulbasit", "rifat")

        @Volatile
        private var activeInstance: AzanPlaybackService? = null

        /** Told once when the azan played as a test is over, however it ends. */
        private var onTestEnded: (() -> Unit)? = null

        private fun endTest() {
            val ended = onTestEnded
            onTestEnded = null
            ended?.invoke()
        }

        fun stopIfRunning(context: Context) {
            activeInstance?.stopAndFinish()
        }

        private fun buildChannel(context: Context): NotificationChannel {
            val text = AppLanguage.localized(context)
            return NotificationChannel(
                CHANNEL_ID,
                text.getString(R.string.azan_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = text.getString(R.string.azan_channel_description)
                setSound(null, null) // MediaPlayer plays the full Azan audio directly
                enableVibration(true)
            }
        }

        fun refreshChannelText(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel(CHANNEL_ID) != null) {
                nm.createNotificationChannel(buildChannel(context))
            }
        }

        fun startAzan(
            context: Context,
            prayerIndex: Int,
            muadhinId: String,
            isTest: Boolean = false,
            onEnded: (() -> Unit)? = null,
        ) {
            val intent = Intent(context, AzanPlaybackService::class.java).apply {
                action = ACTION_PLAY
                putExtra(EXTRA_PRAYER_INDEX, prayerIndex)
                putExtra(EXTRA_MUADHIN_ID, muadhinId)
                putExtra(EXTRA_IS_TEST, isTest)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            // Whatever starts now takes over from a test that is still playing.
            endTest()
            onTestEnded = onEnded
        }
    }

    private var mediaPlayer: MediaPlayer? = null
    private var focusRequest: AudioFocusRequest? = null

    override fun onCreate() {
        super.onCreate()
        activeInstance = this
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        activeInstance = this
        if (intent?.action == ACTION_STOP) {
            stopAndFinish()
            return START_NOT_STICKY
        }

        // Stop Adhkar autoplay if active so audio never overlaps
        AdhkarAutoplayService.stopImmediatelyIfRunning(applicationContext)

        val prayerIndex = (intent?.getIntExtra(EXTRA_PRAYER_INDEX, 0) ?: 0).coerceIn(0, 4)
        val rawMuadhin = intent?.getStringExtra(EXTRA_MUADHIN_ID) ?: "makkah"
        val muadhinId = if (rawMuadhin in VALID_MUADHINS) rawMuadhin else "makkah"
        val isTest = intent?.getBooleanExtra(EXTRA_IS_TEST, false) ?: false

        ensureChannel()
        startForeground(NOTIF_ID, buildNotification(prayerIndex, muadhinId, isTest))
        playOfflineAzan(muadhinId)
        return START_NOT_STICKY
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(buildChannel(applicationContext))
        }
    }

    private fun muadhinDisplayName(text: Context, id: String): String = when (id) {
        "madinah" -> text.getString(R.string.muadhin_madinah)
        "alafasy" -> text.getString(R.string.muadhin_alafasy)
        "abdulbasit" -> text.getString(R.string.muadhin_abdulbasit)
        "rifat" -> text.getString(R.string.muadhin_rifat)
        else -> text.getString(R.string.muadhin_makkah)
    }

    private fun buildNotification(prayerIndex: Int, muadhinId: String, isTest: Boolean): Notification {
        val text = AppLanguage.localized(applicationContext)
        val prayerNames = text.resources.getStringArray(R.array.prayer_names)
        val prayerName = prayerNames[prayerIndex.coerceIn(0, prayerNames.lastIndex)]
        val muadhinName = muadhinDisplayName(text, muadhinId)

        val title = if (isTest) {
            text.getString(R.string.azan_test_title)
        } else {
            text.getString(R.string.azan_notif_title, prayerName)
        }
        val body = text.getString(R.string.azan_notif_body, muadhinName)

        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openPending = PendingIntent.getActivity(
            this,
            NOTIF_ID,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val stopIntent = Intent(this, AzanPlaybackService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPending = PendingIntent.getService(
            this,
            NOTIF_ID + 1,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setContentIntent(openPending)
            .addAction(0, text.getString(R.string.azan_stop_action), stopPending)
            .build()
    }

    private fun extractBundledAzan(muadhinId: String): File? {
        val fileName = "azan_$muadhinId.mp3"
        val dir = File(cacheDir, "azan_audio").apply { mkdirs() }
        val out = File(dir, fileName)
        if (out.exists() && out.length() > 16_000) return out
        return try {
            assets.open("flutter_assets/assets/audio/azan/$fileName").use { input ->
                out.outputStream().use { output -> input.copyTo(output) }
            }
            out
        } catch (_: Exception) {
            null
        }
    }

    private fun playOfflineAzan(muadhinId: String) {
        releasePlayer()
        val file = extractBundledAzan(muadhinId)
        if (file == null) {
            stopAndFinish()
            return
        }

        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        requestAudioFocus(attrs)

        try {
            val mp = MediaPlayer().apply {
                setAudioAttributes(attrs)
                setDataSource(file.absolutePath)
                setOnCompletionListener { stopAndFinish() }
                setOnErrorListener { _, _, _ ->
                    stopAndFinish()
                    true
                }
                prepare()
                start()
            }
            mediaPlayer = mp
        } catch (_: Exception) {
            stopAndFinish()
        }
    }

    private fun requestAudioFocus(attrs: AudioAttributes) {
        val am = getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attrs)
                .build()
            focusRequest = req
            am.requestAudioFocus(req)
        }
    }

    private fun abandonAudioFocus() {
        val am = getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focusRequest?.let { am.abandonAudioFocusRequest(it) }
            focusRequest = null
        }
    }

    private fun releasePlayer() {
        try {
            mediaPlayer?.stop()
        } catch (_: Exception) {}
        try {
            mediaPlayer?.release()
        } catch (_: Exception) {}
        mediaPlayer = null
    }

    private fun stopAndFinish() {
        releasePlayer()
        abandonAudioFocus()
        activeInstance = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
        endTest()
    }

    override fun onDestroy() {
        releasePlayer()
        abandonAudioFocus()
        if (activeInstance === this) {
            activeInstance = null
            endTest()
        }
        super.onDestroy()
    }
}
