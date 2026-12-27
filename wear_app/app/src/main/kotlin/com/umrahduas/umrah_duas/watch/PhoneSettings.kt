package com.umrahduas.umrah_duas.watch

import android.content.Context
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataItem
import com.google.android.gms.wearable.DataMap
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.Wearable
import com.google.android.gms.wearable.WearableListenerService
import com.umrahduas.umrah_duas.AppLanguage
import com.umrahduas.umrah_duas.PrayerTimeEngine
import java.util.Locale

/**
 * City, calculation method, corrections and language, as set in the phone app
 * (WatchSync.kt there). Saved here, so that the watch then works on its own.
 */
object PhoneSettings {
    private const val PATH = "/rafik/settings"
    private const val PREFS = "rafik_watch_sync"
    private const val KEY_SYNCED = "synced"

    fun isSynced(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_SYNCED, false)

    /** Until the phone has spoken, the watch's own language, or English. */
    fun useWatchLanguageUntilSynced(context: Context) {
        if (isSynced(context)) return
        val code = when (Locale.getDefault().language) {
            "ar" -> "ar"
            "ur" -> "ur"
            "id", "in" -> "id"
            else -> "en"
        }
        if (AppLanguage.code(context) != code) AppLanguage.save(context, code)
    }

    /** For what the phone sent before this app was installed or while it was off. */
    fun fetch(context: Context, onChanged: () -> Unit) {
        val app = context.applicationContext
        Wearable.getDataClient(app).dataItems.addOnSuccessListener { items ->
            try {
                if (items.count { save(app, it) } > 0) onChanged()
            } finally {
                items.release()
            }
        }
    }

    fun save(context: Context, item: DataItem): Boolean {
        if (item.uri.path != PATH) return false
        val map = DataMapItem.fromDataItem(item).dataMap
        if (!map.containsKey("lat") || !map.containsKey("lng")) return false
        save(context, map)
        return true
    }

    private fun save(context: Context, map: DataMap) {
        PrayerTimeEngine.saveConfig(
            context,
            lat = map.getDouble("lat"),
            lng = map.getDouble("lng"),
            utcOffsetHours = map.getDouble("utcOffset"),
            useDeviceTz = map.getBoolean("useDeviceTz"),
            cityLabel = map.getString("city", ""),
            methodKey = map.getString("method", "ummAlQura"),
            madhabKey = map.getString("madhab", "shafi"),
            adjustments = map.getIntegerArrayList("adjustments").orEmpty(),
        )
        PrayerTimeEngine.saveHijriAdjustment(context, map.getInt("hijriAdjustment"))
        AppLanguage.save(context, map.getString("language", "ar"))
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putBoolean(KEY_SYNCED, true).apply()
    }
}

/** Woken by the system when the phone app's settings change. */
class PhoneSettingsService : WearableListenerService() {
    override fun onDataChanged(events: DataEventBuffer) {
        for (event in events) {
            if (event.type == DataEvent.TYPE_CHANGED) PhoneSettings.save(this, event.dataItem)
        }
    }
}
