package com.umrahduas.umrah_duas

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import androidx.core.app.NotificationCompat
import java.io.File
import java.util.Locale

/**
 * Foreground Media Service that continuously plays all Morning (20) or Evening (19) Adhkar
 * from the Android Home-Screen Widget until finalized.
 *
 * - Honors each Dhikr's authentic repetition count (×3, ×7, ×10, ×100) just like the main app,
 *   showing live repetition progress (e.g. "التكرار 2 / 3") on both the widget and notification.
 * - Plays the EXACT audio matching the open card (Quran EveryAyah Alafasy MP3s for Quranic
 *   Adhkar, hosted/cached Saudi Arabic MP3s for Prophetic Adhkar, with Arabic TTS fallback).
 * - Monotonic playToken guarantees stale callbacks can NEVER play a mismatched card.
 * - Supports instant ACTION_JUMP_NEXT / ACTION_JUMP_PREV while playing: immediately stops
 *   the current repetition and begins playing the newly opened Dhikr.
 */
class AdhkarAutoplayService : Service() {

    companion object {
        const val ACTION_START = "com.umrahduas.umrah_duas.AUTOPLAY_START"
        const val ACTION_STOP = "com.umrahduas.umrah_duas.AUTOPLAY_STOP"
        const val ACTION_JUMP_NEXT = "com.umrahduas.umrah_duas.AUTOPLAY_JUMP_NEXT"
        const val ACTION_JUMP_PREV = "com.umrahduas.umrah_duas.AUTOPLAY_JUMP_PREV"
        private const val CHANNEL_ID = "umrah_adhkar_autoplay"
        private const val NOTIF_ID = 202
        private const val HOSTED_AUDIO_BASE = "https://umrah-duas-companion.web.app/audio/duas/"
        private const val EVERYAYAH_BASE = "https://everyayah.com/data/Alafasy_128kbps/"

        @Volatile
        private var activeInstance: AdhkarAutoplayService? = null

        fun liveSnapshot(): DuaHomeWidgetProvider.Companion.PlaybackSnapshot? {
            val svc = activeInstance ?: return null
            if (!svc.isRunning) return null
            return DuaHomeWidgetProvider.Companion.PlaybackSnapshot(
                wasPlaying = true,
                isMorning = svc.currentMode == PrayerTimeEngine.AdhkarMode.MORNING,
                mode = svc.currentMode,
                index = svc.currentIndex,
                currentRep = svc.currentRep.coerceAtLeast(1),
            )
        }

        private fun buildChannel(context: Context): NotificationChannel {
            val text = AppLanguage.localized(context)
            return NotificationChannel(
                CHANNEL_ID,
                text.getString(R.string.autoplay_channel_name),
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = text.getString(R.string.autoplay_channel_description)
            }
        }

        /** Rename an existing channel after the app's language changes. */
        fun refreshChannelText(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel(CHANNEL_ID) != null) {
                nm.createNotificationChannel(buildChannel(context))
            }
        }

        fun stopImmediatelyIfRunning(context: Context) {
            val svc = activeInstance
            if (svc != null && svc.isRunning) {
                svc.stopPlaybackAndFinish(keepIndex = true)
            } else {
                val prefs = context.getSharedPreferences("umrah_home_widget_prefs", Context.MODE_PRIVATE)
                if (prefs.getBoolean("widget_adhkar_playing", false)) {
                    val idx = prefs.getInt("widget_adhkar_index", 0)
                    DuaHomeWidgetProvider.setPlaybackState(context, idx, false, 0)
                }
            }
        }
    }

    private data class TrackStep(
        val cacheFileName: String,
        val remoteUrl: String,
    )

    private var mediaPlayer: MediaPlayer? = null
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingTtsText: String? = null
    private var pendingTtsUtteranceId: String? = null
    private var activeTtsUtteranceId: String? = null
    private var activeTtsToken: Long = -1L
    private var activeTtsIdx: Int = 0
    private var activeTtsRep: Int = 1

    private var currentPool: List<DuaHomeWidgetProvider.Companion.AdhkarEntry> = emptyList()
    private var currentIndex = 0
    private var currentRep = 1
    private var currentMode = PrayerTimeEngine.AdhkarMode.MORNING
    private var isRunning = false
    private var playToken = 0L
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onCreate() {
        super.onCreate()
        activeInstance = this
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        activeInstance = this
        when (intent?.action) {
            ACTION_STOP -> {
                stopPlaybackAndFinish(keepIndex = true)
                return START_NOT_STICKY
            }

            ACTION_JUMP_NEXT -> {
                ensureChannel()
                if (!isRunning || currentPool.isEmpty()) {
                    currentMode = DuaHomeWidgetProvider.activeMode(applicationContext)
                    currentPool = DuaHomeWidgetProvider.activePool(applicationContext, currentMode)
                    if (currentPool.isEmpty()) {
                        stopPlaybackAndFinish(keepIndex = false)
                        return START_NOT_STICKY
                    }
                    val saved = DuaHomeWidgetProvider.getSavedIndex(applicationContext, currentPool.size)
                    currentIndex = (saved + 1).mod(currentPool.size)
                    isRunning = true
                    startForeground(NOTIF_ID, buildNotification(currentIndex, 1))
                    playIndex(currentIndex)
                } else {
                    val nextIdx = (currentIndex + 1).mod(currentPool.size)
                    playIndex(nextIdx)
                }
                return START_NOT_STICKY
            }

            ACTION_JUMP_PREV -> {
                ensureChannel()
                if (!isRunning || currentPool.isEmpty()) {
                    currentMode = DuaHomeWidgetProvider.activeMode(applicationContext)
                    currentPool = DuaHomeWidgetProvider.activePool(applicationContext, currentMode)
                    if (currentPool.isEmpty()) {
                        stopPlaybackAndFinish(keepIndex = false)
                        return START_NOT_STICKY
                    }
                    val saved = DuaHomeWidgetProvider.getSavedIndex(applicationContext, currentPool.size)
                    currentIndex = (saved - 1).mod(currentPool.size)
                    isRunning = true
                    startForeground(NOTIF_ID, buildNotification(currentIndex, 1))
                    playIndex(currentIndex)
                } else {
                    val prevIdx = (currentIndex - 1).mod(currentPool.size)
                    playIndex(prevIdx)
                }
                return START_NOT_STICKY
            }

            else -> {
                // ACTION_START: start from the currently visible card on the widget
                ensureChannel()
                currentMode = DuaHomeWidgetProvider.activeMode(applicationContext)
                currentPool = DuaHomeWidgetProvider.activePool(applicationContext, currentMode)
                if (currentPool.isEmpty()) {
                    stopPlaybackAndFinish(keepIndex = false)
                    return START_NOT_STICKY
                }
                val startIdx = DuaHomeWidgetProvider.getSavedIndex(applicationContext, currentPool.size)
                currentIndex = startIdx
                isRunning = true

                startForeground(NOTIF_ID, buildNotification(currentIndex, 1))
                playIndex(currentIndex)
                return START_NOT_STICKY
            }
        }
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(buildChannel(this))
        }
    }

    private fun buildNotification(idx: Int, rep: Int): android.app.Notification {
        val text = AppLanguage.localized(this)
        val period = text.getString(
            when (currentMode) {
                PrayerTimeEngine.AdhkarMode.MORNING -> R.string.morning_title
                PrayerTimeEngine.AdhkarMode.AFTER_PRAYER -> R.string.after_prayer_title
                PrayerTimeEngine.AdhkarMode.EVENING -> R.string.evening_title
            },
        )
        val entry = currentPool.getOrNull(idx)
        val subtitle = if (entry != null) {
            val repPart = if (entry.repeat > 1) {
                text.getString(
                    R.string.autoplay_repeat,
                    rep.toString(),
                    entry.repeat.toString(),
                )
            } else {
                ""
            }
            "${AppLanguage.duaTitle(this, entry.title)} (${idx + 1}/${currentPool.size})$repPart"
        } else {
            period
        }

        val nextIntent = Intent(this, AdhkarAutoplayService::class.java).apply {
            action = ACTION_JUMP_NEXT
        }
        val nextPending = PendingIntent.getService(
            this,
            205,
            nextIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val stopIntent = Intent(this, AdhkarAutoplayService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPending = PendingIntent.getService(
            this,
            203,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(DuaHomeWidgetProvider.EXTRA_FROM_ADHKAR_WIDGET, true)
        }
        val openPending = PendingIntent.getActivity(
            this,
            204,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(period)
            .setContentText(subtitle)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(openPending)
            .addAction(0, text.getString(R.string.autoplay_next), nextPending)
            .addAction(0, text.getString(R.string.autoplay_stop), stopPending)
            .build()
    }

    private fun buildTracksForEntry(entry: DuaHomeWidgetProvider.Companion.AdhkarEntry): List<TrackStep> {
        val surah = entry.surahNum
        val start = entry.startAyah
        if (surah != null && start != null) {
            val end = (entry.endAyah ?: start).coerceAtLeast(start)
            val sStr = surah.toString().padStart(3, '0')
            val steps = ArrayList<TrackStep>(end - start + 1)
            for (ayah in start..end) {
                val aStr = ayah.toString().padStart(3, '0')
                steps.add(
                    TrackStep(
                        cacheFileName = "${surah}_${ayah}.mp3",
                        remoteUrl = "$EVERYAYAH_BASE$sStr$aStr.mp3",
                    ),
                )
            }
            return steps
        }

        val audioId = entry.audioId
        if (!audioId.isNullOrBlank()) {
            return listOf(
                TrackStep(
                    cacheFileName = "dua_$audioId.mp3",
                    remoteUrl = "$HOSTED_AUDIO_BASE$audioId.mp3",
                ),
            )
        }
        return emptyList()
    }

    private fun stopCurrentAudioImmediately() {
        playToken++
        mainHandler.removeCallbacksAndMessages(null)
        pendingTtsText = null
        pendingTtsUtteranceId = null
        activeTtsUtteranceId = null
        activeTtsToken = -1L
        releaseMediaPlayer()
        try {
            tts?.stop()
        } catch (_: Exception) {}
    }

    private fun playIndex(idx: Int) {
        if (!isRunning) return
        if (idx < 0 || idx >= currentPool.size) {
            // Reached the end of all Morning/Evening Adhkar!
            stopPlaybackAndFinish(keepIndex = false)
            return
        }

        stopCurrentAudioImmediately()
        val myToken = playToken
        currentIndex = idx
        currentRep = 1

        val entry = currentPool[idx]
        val tracks = buildTracksForEntry(entry)
        startRepetition(entry, idx, tracks, 1, myToken)
    }

    private fun startRepetition(
        entry: DuaHomeWidgetProvider.Companion.AdhkarEntry,
        idx: Int,
        tracks: List<TrackStep>,
        rep: Int,
        myToken: Long,
    ) {
        if (!isRunning || myToken != playToken) return

        currentRep = rep
        DuaHomeWidgetProvider.setPlaybackState(applicationContext, idx, true, rep, currentMode)

        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(NOTIF_ID, buildNotification(idx, rep))

        if (tracks.isEmpty()) {
            speakWithTtsFallback(entry, idx, tracks, rep, myToken)
            return
        }
        playTrackStep(entry, idx, tracks, 0, rep, myToken)
    }

    private fun onRepetitionFinished(
        entry: DuaHomeWidgetProvider.Companion.AdhkarEntry,
        idx: Int,
        tracks: List<TrackStep>,
        rep: Int,
        myToken: Long,
    ) {
        if (!isRunning || myToken != playToken) return
        val totalReps = entry.repeat.coerceAtLeast(1)
        if (rep < totalReps) {
            mainHandler.postDelayed({
                if (isRunning && myToken == playToken) {
                    startRepetition(entry, idx, tracks, rep + 1, myToken)
                }
            }, 350)
        } else {
            mainHandler.postDelayed({
                if (isRunning && myToken == playToken) {
                    playIndex(idx + 1)
                }
            }, 550)
        }
    }

    private fun playTrackStep(
        entry: DuaHomeWidgetProvider.Companion.AdhkarEntry,
        idx: Int,
        tracks: List<TrackStep>,
        trackPos: Int,
        rep: Int,
        myToken: Long,
    ) {
        if (!isRunning || myToken != playToken) return
        if (trackPos >= tracks.size) {
            onRepetitionFinished(entry, idx, tracks, rep, myToken)
            return
        }

        releaseMediaPlayer()
        val step = tracks[trackPos]
        val cachedFile = File(filesDir, "umrah_audio_cache/${step.cacheFileName}")
        val dataSource = if (cachedFile.exists() && cachedFile.length() > 1024) {
            cachedFile.absolutePath
        } else {
            step.remoteUrl
        }

        try {
            val mp = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                        .build(),
                )
                setDataSource(dataSource)
                setOnPreparedListener { player ->
                    if (isRunning && myToken == playToken) {
                        player.start()
                    } else {
                        try {
                            player.release()
                        } catch (_: Exception) {}
                    }
                }
                setOnCompletionListener {
                    if (isRunning && myToken == playToken) {
                        if (trackPos + 1 < tracks.size) {
                            playTrackStep(entry, idx, tracks, trackPos + 1, rep, myToken)
                        } else {
                            onRepetitionFinished(entry, idx, tracks, rep, myToken)
                        }
                    }
                }
                setOnErrorListener { _, _, _ ->
                    if (isRunning && myToken == playToken) {
                        speakWithTtsFallback(entry, idx, tracks, rep, myToken)
                    }
                    true
                }
                prepareAsync()
            }
            mediaPlayer = mp
        } catch (_: Exception) {
            if (isRunning && myToken == playToken) {
                speakWithTtsFallback(entry, idx, tracks, rep, myToken)
            }
        }
    }

    private fun speakWithTtsFallback(
        entry: DuaHomeWidgetProvider.Companion.AdhkarEntry,
        idx: Int,
        tracks: List<TrackStep>,
        rep: Int,
        myToken: Long,
    ) {
        if (!isRunning || myToken != playToken) return
        val utteranceId = "adhkar_${myToken}_$rep"
        activeTtsUtteranceId = utteranceId
        activeTtsToken = myToken
        activeTtsIdx = idx
        activeTtsRep = rep
        pendingTtsText = entry.speech
        pendingTtsUtteranceId = utteranceId

        if (tts == null) {
            tts = TextToSpeech(applicationContext) { status ->
                if (status == TextToSpeech.SUCCESS) {
                    ttsReady = true
                    tts?.language = Locale("ar", "SA")
                    tts?.setSpeechRate(0.9f)
                    tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                        override fun onStart(uid: String?) {}
                        override fun onDone(uid: String?) {
                            handleTtsComplete(uid, delayMs = 350)
                        }

                        @Deprecated("Deprecated in Java")
                        override fun onError(uid: String?) {
                            handleTtsComplete(uid, delayMs = 700)
                        }
                    })
                    val queuedText = pendingTtsText
                    val queuedUid = pendingTtsUtteranceId
                    if (isRunning && queuedText != null && queuedUid != null && queuedUid == activeTtsUtteranceId) {
                        tts?.speak(queuedText, TextToSpeech.QUEUE_FLUSH, null, queuedUid)
                    }
                } else {
                    stopPlaybackAndFinish(keepIndex = true)
                }
            }
        } else if (ttsReady) {
            tts?.speak(entry.speech, TextToSpeech.QUEUE_FLUSH, null, utteranceId)
        }
    }

    private fun handleTtsComplete(uid: String?, delayMs: Long) {
        if (!isRunning || uid == null || uid != activeTtsUtteranceId) return
        val doneToken = activeTtsToken
        if (doneToken != playToken) return
        val idx = activeTtsIdx
        val rep = activeTtsRep
        val entry = currentPool.getOrNull(idx) ?: return
        val totalReps = entry.repeat.coerceAtLeast(1)
        val tracks = buildTracksForEntry(entry)

        if (rep < totalReps) {
            mainHandler.postDelayed({
                if (isRunning && doneToken == playToken) {
                    startRepetition(entry, idx, tracks, rep + 1, doneToken)
                }
            }, delayMs)
        } else {
            mainHandler.postDelayed({
                if (isRunning && doneToken == playToken) {
                    playIndex(idx + 1)
                }
            }, delayMs + 200)
        }
    }

    private fun releaseMediaPlayer() {
        val mp = mediaPlayer
        mediaPlayer = null
        if (mp != null) {
            try {
                mp.setOnPreparedListener(null)
                mp.setOnCompletionListener(null)
                mp.setOnErrorListener(null)
                if (mp.isPlaying) mp.stop()
            } catch (_: Exception) {}
            try {
                mp.release()
            } catch (_: Exception) {}
        }
    }

    private fun stopPlaybackAndFinish(keepIndex: Boolean) {
        isRunning = false
        stopCurrentAudioImmediately()
        try {
            tts?.shutdown()
        } catch (_: Exception) {}
        tts = null
        ttsReady = false

        val finalIdx = if (keepIndex) currentIndex else 0
        DuaHomeWidgetProvider.setPlaybackState(applicationContext, finalIdx, false, 0, currentMode)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    override fun onDestroy() {
        if (activeInstance === this) {
            activeInstance = null
        }
        isRunning = false
        stopCurrentAudioImmediately()
        try {
            tts?.shutdown()
        } catch (_: Exception) {}
        tts = null
        ttsReady = false
        DuaHomeWidgetProvider.setPlaybackState(applicationContext, currentIndex, false, 0, currentMode)
        super.onDestroy()
    }
}
