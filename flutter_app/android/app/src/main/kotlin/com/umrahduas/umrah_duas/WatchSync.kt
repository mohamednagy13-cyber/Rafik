package com.umrahduas.umrah_duas

import android.content.Context
import android.util.Log
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable

/**
 * Hands the city, calculation method, corrections and language to Rafiqy on the user's
 * watch (PhoneSettings.kt in wear_app). Google Play services delivers it when the watch
 * is next in reach, and does nothing when the settings are the same as last time.
 */
object WatchSync {
    private const val PATH = "/rafik/settings"

    fun send(context: Context) {
        val config = PrayerTimeEngine.loadConfig(context)
        val request = PutDataMapRequest.create(PATH).apply {
            dataMap.putDouble("lat", config.lat)
            dataMap.putDouble("lng", config.lng)
            dataMap.putDouble("utcOffset", config.tzHours)
            dataMap.putBoolean("useDeviceTz", PrayerTimeEngine.usesDeviceTimeZone(context))
            dataMap.putString("city", config.cityLabel)
            dataMap.putString("method", config.method)
            dataMap.putString("madhab", config.madhab)
            dataMap.putIntegerArrayList("adjustments", ArrayList(config.adjustments))
            dataMap.putInt("hijriAdjustment", config.hijriAdjustment)
            dataMap.putString("language", AppLanguage.code(context))
        }
        // Most phones have no watch, and some no Play services: neither is an error.
        Wearable.getDataClient(context).putDataItem(request.asPutDataRequest().setUrgent())
            .addOnFailureListener { Log.d("WatchSync", "No watch to send to: $it") }
    }
}
