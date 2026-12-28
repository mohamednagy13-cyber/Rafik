package com.umrahduas.umrah_duas

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * Widget 2: Prayer-Aware Morning, After-Prayer (خاتمة الصلاة), and Evening Adhkar Widget.
 *
 * - Auto-switches by real calculated prayer times (via PrayerTimeEngine):
 *     * 0..25 min after any prayer -> After-Prayer Adhkar
 *     * Between Fajr and Dhuhr -> Morning Adhkar
 *     * After Isha (until Fajr) -> Evening Adhkar
 *     * Between Dhuhr and Isha -> After-Prayer Adhkar
 * - Elegant 3-pill selector right on the widget lets the user switch instantly
 *   between Morning / After-Prayer / Evening at any time; resets to auto at the next prayer.
 * - Dynamically mirrors the app's configured Dua font size (18..34 px -> 17..29 sp).
 */
class DuaHomeWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_PREV_DUA = "com.umrahduas.umrah_duas.ACTION_PREV_DUA"
        const val ACTION_NEXT_DUA = "com.umrahduas.umrah_duas.ACTION_NEXT_DUA"
        const val ACTION_TOGGLE_AUTOPLAY = "com.umrahduas.umrah_duas.ACTION_TOGGLE_AUTOPLAY"
        const val ACTION_MODE_MORNING = "com.umrahduas.umrah_duas.ACTION_MODE_MORNING"
        const val ACTION_MODE_AFTER_PRAYER = "com.umrahduas.umrah_duas.ACTION_MODE_AFTER_PRAYER"
        const val ACTION_MODE_EVENING = "com.umrahduas.umrah_duas.ACTION_MODE_EVENING"
        const val EXTRA_FROM_ADHKAR_WIDGET = "com.umrahduas.umrah_duas.EXTRA_FROM_ADHKAR_WIDGET"

        private val USUAL_SIZE = WidgetLook.Size(320, 230)

        private const val PREFS_NAME = "umrah_home_widget_prefs"
        private const val KEY_INDEX = "widget_adhkar_index"
        private const val KEY_IS_PLAYING = "widget_adhkar_playing"
        private const val KEY_CURRENT_REP = "widget_adhkar_rep"
        private const val KEY_MODE = "widget_adhkar_mode"
        private const val KEY_MANUAL_MODE = "widget_adhkar_manual_mode"
        private const val KEY_FONT_SIZE = "widget_dua_font_size"

        data class PlaybackSnapshot(
            val wasPlaying: Boolean,
            val isMorning: Boolean,
            val mode: PrayerTimeEngine.AdhkarMode,
            val index: Int,
            val currentRep: Int,
        )

        data class AdhkarEntry(
            val title: String,
            val text: String,
            val speech: String,
            val audioId: String?,
            val surahNum: Int?,
            val startAyah: Int?,
            val endAyah: Int?,
            val repeat: Int,
        )

        private data class RawAdhkar(
            val timeOfDay: String?,
            val title: String,
            val titleMorning: String?,
            val titleEvening: String?,
            val dua: String,
            val duaMorning: String?,
            val duaEvening: String?,
            val speech: String,
            val speechMorning: String?,
            val speechEvening: String?,
            val audioId: String?,
            val audioIdMorning: String?,
            val audioIdEvening: String?,
            val surahNum: Int?,
            val startAyah: Int?,
            val endAyah: Int?,
            val repeat: Int,
        ) {
            fun resolve(mode: PrayerTimeEngine.AdhkarMode): AdhkarEntry {
                if (mode == PrayerTimeEngine.AdhkarMode.AFTER_PRAYER) {
                    return AdhkarEntry(
                        title = title,
                        text = dua,
                        speech = speech.ifBlank { dua },
                        audioId = audioId?.takeIf { it.isNotBlank() },
                        surahNum = surahNum,
                        startAyah = startAyah,
                        endAyah = endAyah,
                        repeat = repeat,
                    )
                }
                val isMorning = mode == PrayerTimeEngine.AdhkarMode.MORNING
                val resolvedTitle = (if (isMorning) titleMorning else titleEvening) ?: title
                val resolvedDua = (if (isMorning) duaMorning else duaEvening) ?: dua
                val resolvedSpeech = (if (isMorning) speechMorning else speechEvening) ?: speech
                val resolvedAudio = (if (isMorning) audioIdMorning else audioIdEvening) ?: audioId
                return AdhkarEntry(
                    title = resolvedTitle,
                    text = resolvedDua,
                    speech = resolvedSpeech.ifBlank { resolvedDua },
                    audioId = resolvedAudio?.takeIf { it.isNotBlank() },
                    surahNum = surahNum,
                    startAyah = startAyah,
                    endAyah = endAyah,
                    repeat = repeat,
                )
            }
        }

        @Volatile
        private var cachedRawAdhkar: List<RawAdhkar>? = null

        private fun optNullableString(obj: JSONObject, key: String): String? {
            if (!obj.has(key) || obj.isNull(key)) return null
            val v = obj.optString(key, "").trim()
            return v.ifEmpty { null }
        }

        private fun optNullableInt(obj: JSONObject, key: String): Int? {
            if (!obj.has(key) || obj.isNull(key)) return null
            val v = obj.optInt(key, -1)
            return if (v >= 0) v else null
        }

        private fun loadRawAdhkar(context: Context): List<RawAdhkar> {
            cachedRawAdhkar?.let { return it }
            return try {
                val jsonText = context.assets
                    .open("flutter_assets/assets/data/duas.json")
                    .bufferedReader(Charsets.UTF_8)
                    .use { it.readText() }
                val root = JSONObject(jsonText)
                val arr = root.getJSONArray("adhkar")
                val list = ArrayList<RawAdhkar>(arr.length())
                for (i in 0 until arr.length()) {
                    val o = arr.getJSONObject(i)
                    val dua = o.optString("dua", "")
                    val speech = o.optString("speech", dua)
                    list.add(
                        RawAdhkar(
                            timeOfDay = optNullableString(o, "timeOfDay"),
                            title = o.optString("title", ""),
                            titleMorning = optNullableString(o, "titleMorning"),
                            titleEvening = optNullableString(o, "titleEvening"),
                            dua = dua,
                            duaMorning = optNullableString(o, "duaMorning"),
                            duaEvening = optNullableString(o, "duaEvening"),
                            speech = speech,
                            speechMorning = optNullableString(o, "speechMorning"),
                            speechEvening = optNullableString(o, "speechEvening"),
                            audioId = optNullableString(o, "audioId"),
                            audioIdMorning = optNullableString(o, "audioIdMorning"),
                            audioIdEvening = optNullableString(o, "audioIdEvening"),
                            surahNum = optNullableInt(o, "surahNum"),
                            startAyah = optNullableInt(o, "startAyah"),
                            endAyah = optNullableInt(o, "endAyah"),
                            repeat = o.optInt("repeat", 1).coerceAtLeast(1),
                        ),
                    )
                }
                if (list.isNotEmpty()) {
                    cachedRawAdhkar = list
                }
                list
            } catch (_: Exception) {
                fallbackAdhkar()
            }
        }

        private fun fallbackAdhkar(): List<RawAdhkar> = listOf(
            RawAdhkar(
                timeOfDay = "both",
                title = "٥. سَيِّدُ الِاسْتِغْفَارِ",
                titleMorning = null,
                titleEvening = null,
                dua = "«اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ»",
                duaMorning = null,
                duaEvening = null,
                speech = "اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ",
                speechMorning = null,
                speechEvening = null,
                audioId = "adhkar_4",
                audioIdMorning = null,
                audioIdEvening = null,
                surahNum = null,
                startAyah = null,
                endAyah = null,
                repeat = 1,
            ),
        )

        fun activeMode(context: Context): PrayerTimeEngine.AdhkarMode {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val manual = PrayerTimeEngine.AdhkarMode.fromKey(prefs.getString(KEY_MANUAL_MODE, null))
            return manual ?: PrayerTimeEngine.autoAdhkarMode(context)
        }

        fun setManualMode(context: Context, mode: PrayerTimeEngine.AdhkarMode) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putString(KEY_MANUAL_MODE, mode.key)
                .putString(KEY_MODE, mode.key)
                .putInt(KEY_INDEX, 0)
                .apply()
            refreshAllWidgets(context)
        }

        /** Called when a prayer time arrives so After-Prayer Adhkar activates automatically. */
        fun clearManualMode(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .remove(KEY_MANUAL_MODE)
                .putInt(KEY_INDEX, 0)
                .apply()
        }

        fun saveFontSizeAndRefresh(context: Context, appFontSize: Float) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putFloat(KEY_FONT_SIZE, appFontSize.coerceIn(18f, 34f))
                .apply()
            refreshAllWidgets(context)
        }

        private fun widgetSpForAppFont(appFontSize: Float): Float {
            val t = ((appFontSize - 18f) / 16f).coerceIn(0f, 1f)
            return 17f + t * 12f // Amiri is a small face: 18 -> 17sp, 26 -> 23sp, 34 -> 29sp
        }

        fun activePool(
            context: Context,
            mode: PrayerTimeEngine.AdhkarMode = activeMode(context),
        ): List<AdhkarEntry> {
            val raw = loadRawAdhkar(context)
            val filtered = if (mode == PrayerTimeEngine.AdhkarMode.AFTER_PRAYER) {
                raw.filter { it.timeOfDay == "afterPrayer" }.map { it.resolve(mode) }
            } else {
                raw.filter {
                    it.timeOfDay == null || it.timeOfDay == "both" || it.timeOfDay == mode.key
                }.map { it.resolve(mode) }
            }
            return if (filtered.isNotEmpty()) filtered else fallbackAdhkar().map { it.resolve(mode) }
        }

        fun getSavedIndex(context: Context, poolSize: Int): Int {
            if (poolSize <= 0) return 0
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            return prefs.getInt(KEY_INDEX, 0).mod(poolSize)
        }

        fun setPlaybackState(
            context: Context,
            index: Int,
            isPlaying: Boolean,
            currentRep: Int = 0,
            mode: PrayerTimeEngine.AdhkarMode = activeMode(context),
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putInt(KEY_INDEX, index)
                .putBoolean(KEY_IS_PLAYING, isPlaying)
                .putInt(KEY_CURRENT_REP, if (isPlaying) currentRep else 0)
                .putString(KEY_MODE, mode.key)
                .apply()
            refreshAllWidgets(context)
        }

        fun getPlaybackSnapshot(context: Context): PlaybackSnapshot {
            AdhkarAutoplayService.liveSnapshot()?.let { return it }
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val mode = PrayerTimeEngine.AdhkarMode.fromKey(prefs.getString(KEY_MODE, null))
                ?: activeMode(context)
            val pool = activePool(context, mode)
            val idx = if (pool.isNotEmpty()) prefs.getInt(KEY_INDEX, 0).mod(pool.size) else 0
            val wasPlaying = prefs.getBoolean(KEY_IS_PLAYING, false)
            val rep = prefs.getInt(KEY_CURRENT_REP, 1).coerceAtLeast(1)
            return PlaybackSnapshot(
                wasPlaying = wasPlaying,
                isMorning = mode == PrayerTimeEngine.AdhkarMode.MORNING,
                mode = mode,
                index = idx,
                currentRep = rep,
            )
        }

        fun refreshAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, DuaHomeWidgetProvider::class.java),
            )
            for (id in ids) {
                updateWidgetView(context, manager, id)
            }
        }

        fun updateWidgetView(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val size = WidgetLook.size(appWidgetManager, appWidgetId, USUAL_SIZE)
            appWidgetManager.updateAppWidget(appWidgetId, buildViews(context, size))
        }

        fun buildViews(context: Context, size: WidgetLook.Size): RemoteViews {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val mode = activeMode(context)
            val pool = activePool(context, mode)
            val idx = prefs.getInt(KEY_INDEX, 0).mod(pool.size)
            val isPlaying = prefs.getBoolean(KEY_IS_PLAYING, false)
            val currentRep = prefs.getInt(KEY_CURRENT_REP, 0)
            val appFontSize = prefs.getFloat(KEY_FONT_SIZE, 26f)
            val entry = pool[idx]

            val text = AppLanguage.localized(context)
            val repeatText = when {
                entry.repeat > 1 && isPlaying && currentRep > 0 ->
                    text.getString(
                        R.string.widget_repeat_progress,
                        currentRep.toString(),
                        entry.repeat.toString(),
                    )
                entry.repeat > 1 ->
                    text.getString(R.string.widget_repeat_total, entry.repeat.toString())
                else -> ""
            }

            val views = RemoteViews(context.packageName, R.layout.dua_home_widget)
            WidgetLook.setDirection(context, views, R.id.widget_root)
            views.setContentDescription(
                R.id.widget_prev_btn,
                text.getString(R.string.widget_previous),
            )
            views.setContentDescription(
                R.id.widget_next_btn,
                text.getString(R.string.widget_next),
            )

            val modes = listOf(
                Triple(R.id.widget_mode_morning, PrayerTimeEngine.AdhkarMode.MORNING, R.string.widget_pill_morning),
                Triple(R.id.widget_mode_after_prayer, PrayerTimeEngine.AdhkarMode.AFTER_PRAYER, R.string.widget_pill_after_prayer),
                Triple(R.id.widget_mode_evening, PrayerTimeEngine.AdhkarMode.EVENING, R.string.widget_pill_evening),
            )
            for ((viewId, viewMode, label) in modes) {
                val active = viewMode == mode
                views.setTextViewText(viewId, text.getString(label))
                views.setInt(
                    viewId,
                    "setBackgroundResource",
                    if (active) R.drawable.widget_gold else 0,
                )
                views.setTextColor(viewId, if (active) WidgetLook.GOLD_INK else WidgetLook.CREAM)
            }

            // The dua comes first: on a low widget the rows around it give way.
            val showModes = size.height >= 160
            val showDetails = size.height >= 190
            views.setViewVisibility(R.id.widget_modes, if (showModes) View.VISIBLE else View.GONE)
            views.setViewVisibility(
                R.id.widget_details,
                if (showDetails) View.VISIBLE else View.GONE,
            )
            val rows = 24 + 48 + (if (showModes) 42 else 0) + (if (showDetails) 21 else 0)
            WidgetLook.setText(
                context,
                views,
                R.id.widget_dua_text,
                entry.text,
                WidgetLook.DUA_FONT,
                sizeSp = widgetSpForAppFont(appFontSize),
                smallest = 13f,
                room = WidgetLook.Size(size.width - 28, size.height - rows),
                centered = true,
            )
            views.setTextViewText(R.id.widget_counter_pill, "${idx + 1} / ${pool.size}")
            views.setTextViewText(R.id.widget_repeat_pill, repeatText)
            views.setTextViewText(R.id.widget_title, AppLanguage.duaTitle(context, entry.title))

            views.setTextViewText(
                R.id.widget_autoplay_text,
                if (isPlaying) {
                    text.getString(
                        R.string.widget_stop,
                        (idx + 1).toString(),
                        pool.size.toString(),
                    )
                } else {
                    text.getString(R.string.widget_play_all)
                },
            )
            views.setImageViewResource(
                R.id.widget_autoplay_icon,
                if (isPlaying) R.drawable.widget_ic_stop else R.drawable.widget_ic_play,
            )

            // Tap card -> launch app with handoff extra
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra(EXTRA_FROM_ADHKAR_WIDGET, true)
            }
            val launchPending = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, launchPending)

            // Wire 3 mode selector pills
            fun modePending(action: String, reqCode: Int): PendingIntent {
                val i = Intent(context, DuaHomeWidgetProvider::class.java).apply { this.action = action }
                return PendingIntent.getBroadcast(
                    context,
                    reqCode,
                    i,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
            }
            views.setOnClickPendingIntent(R.id.widget_mode_morning, modePending(ACTION_MODE_MORNING, 21))
            views.setOnClickPendingIntent(R.id.widget_mode_after_prayer, modePending(ACTION_MODE_AFTER_PRAYER, 22))
            views.setOnClickPendingIntent(R.id.widget_mode_evening, modePending(ACTION_MODE_EVENING, 23))

            // Wire Play / Prev / Next controls
            views.setOnClickPendingIntent(R.id.widget_autoplay_btn, modePending(ACTION_TOGGLE_AUTOPLAY, 2))
            views.setOnClickPendingIntent(R.id.widget_prev_btn, modePending(ACTION_PREV_DUA, 3))
            views.setOnClickPendingIntent(R.id.widget_next_btn, modePending(ACTION_NEXT_DUA, 1))
            return views
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val pool = activePool(context)
        if (!prefs.getBoolean(KEY_IS_PLAYING, false) && pool.isNotEmpty()) {
            val nextIdx = (prefs.getInt(KEY_INDEX, 0) + 1).mod(pool.size)
            prefs.edit().putInt(KEY_INDEX, nextIdx).apply()
        }
        for (id in appWidgetIds) {
            updateWidgetView(context, appWidgetManager, id)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) = updateWidgetView(context, appWidgetManager, appWidgetId)

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val pool = activePool(context)
        val isPlaying = prefs.getBoolean(KEY_IS_PLAYING, false)

        when (intent.action) {
            ACTION_MODE_MORNING, ACTION_MODE_AFTER_PRAYER, ACTION_MODE_EVENING -> {
                val chosen = when (intent.action) {
                    ACTION_MODE_MORNING -> PrayerTimeEngine.AdhkarMode.MORNING
                    ACTION_MODE_AFTER_PRAYER -> PrayerTimeEngine.AdhkarMode.AFTER_PRAYER
                    else -> PrayerTimeEngine.AdhkarMode.EVENING
                }
                if (isPlaying) {
                    AdhkarAutoplayService.stopImmediatelyIfRunning(context)
                }
                setManualMode(context, chosen)
            }

            ACTION_NEXT_DUA -> {
                if (isPlaying) {
                    val svcIntent = Intent(context, AdhkarAutoplayService::class.java).apply {
                        action = AdhkarAutoplayService.ACTION_JUMP_NEXT
                    }
                    startServiceSafe(context, svcIntent)
                } else if (pool.isNotEmpty()) {
                    val nextIdx = (prefs.getInt(KEY_INDEX, 0) + 1).mod(pool.size)
                    prefs.edit().putInt(KEY_INDEX, nextIdx).apply()
                    refreshAllWidgets(context)
                }
            }

            ACTION_PREV_DUA -> {
                if (isPlaying) {
                    val svcIntent = Intent(context, AdhkarAutoplayService::class.java).apply {
                        action = AdhkarAutoplayService.ACTION_JUMP_PREV
                    }
                    startServiceSafe(context, svcIntent)
                } else if (pool.isNotEmpty()) {
                    val prevIdx = (prefs.getInt(KEY_INDEX, 0) - 1).mod(pool.size)
                    prefs.edit().putInt(KEY_INDEX, prevIdx).apply()
                    refreshAllWidgets(context)
                }
            }

            ACTION_TOGGLE_AUTOPLAY -> {
                val svcIntent = Intent(context, AdhkarAutoplayService::class.java).apply {
                    action = if (isPlaying) {
                        AdhkarAutoplayService.ACTION_STOP
                    } else {
                        AdhkarAutoplayService.ACTION_START
                    }
                }
                if (isPlaying) {
                    try {
                        context.startService(svcIntent)
                    } catch (_: Exception) {
                        val idx = getSavedIndex(context, pool.size)
                        setPlaybackState(context, idx, false)
                    }
                } else {
                    startServiceSafe(context, svcIntent)
                }
            }
        }
    }

    private fun startServiceSafe(context: Context, svcIntent: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(svcIntent)
        } else {
            context.startService(svcIntent)
        }
    }
}
