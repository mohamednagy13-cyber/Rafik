package com.umrahduas.umrah_duas

import android.content.Context
import java.util.Calendar
import java.util.TimeZone
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.atan
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.tan

/**
 * Shared offline astronomical Prayer Time & Hijri Date engine.
 * Used by PrayerTimesWidgetProvider, PrayerAlarmScheduler, and DuaHomeWidgetProvider
 * so widgets, Azan alarms, and prayer-aware Adhkar windows always agree to the minute.
 */
object PrayerTimeEngine {
    const val PREFS_NAME = "umrah_prayer_widget_prefs"

    enum class AdhkarMode(val key: String) {
        MORNING("morning"),
        AFTER_PRAYER("afterPrayer"),
        EVENING("evening");

        companion object {
            fun fromKey(key: String?): AdhkarMode? = values().firstOrNull { it.key == key }
        }
    }

    /**
     * Automatic prayer-aware Adhkar mode:
     *  - 0..25 min after any of the 5 prayers -> AFTER_PRAYER (خاتمة الصلاة)
     *  - Between Fajr and Dhuhr -> MORNING (أذكار الصباح)
     *  - After Isha (until Fajr) -> EVENING (أذكار المساء)
     *  - Between Dhuhr and Isha (outside post-prayer windows) -> AFTER_PRAYER
     */
    fun autoAdhkarMode(
        context: Context,
        utcNowMs: Long = System.currentTimeMillis(),
        afterPrayerWindowMinutes: Int = 25,
    ): AdhkarMode {
        val config = loadConfig(context)
        val today = computeDay(config, dayOffset = 0, utcNowMs = utcNowMs)
        val nowMin = nowMinutesInCity(config, utcNowMs)
        val mins = today.minutes
        for (pMin in mins) {
            val diff = nowMin - pMin
            if (diff in 0 until afterPrayerWindowMinutes) return AdhkarMode.AFTER_PRAYER
        }
        if (nowMin in mins[0] until mins[1]) return AdhkarMode.MORNING
        if (nowMin >= mins[4] || nowMin < mins[0]) return AdhkarMode.EVENING
        return AdhkarMode.AFTER_PRAYER
    }

    enum class AdhkarMode(val key: String) {
        MORNING("morning"),
        AFTER_PRAYER("afterPrayer"),
        EVENING("evening");

        companion object {
            fun fromKey(key: String?): AdhkarMode? = when (key) {
                "morning" -> MORNING
                "afterPrayer" -> AFTER_PRAYER
                "evening" -> EVENING
                else -> null
            }
        }
    }

    /**
     * Automatically determines which Adhkar collection should show right now
     * based on the user's real calculated 5 daily prayer times:
     *  - 0..25 min after any of the 5 prayers -> AFTER_PRAYER (خاتمة الصلاة)
     *  - Between Fajr and Dhuhr -> MORNING (أذكار الصباح)
     *  - After Isha (or before Fajr) -> EVENING (أذكار المساء)
     *  - Between Dhuhr and Isha (outside post-prayer windows) -> AFTER_PRAYER
     */
    fun autoAdhkarMode(context: Context, utcNowMs: Long = System.currentTimeMillis()): AdhkarMode {
        val config = loadConfig(context)
        val today = computeDay(config, dayOffset = 0, utcNowMs = utcNowMs)
        val nowMin = nowMinutesInCity(config, utcNowMs)
        val mins = today.minutes // [Fajr, Dhuhr, Asr, Maghrib, Isha]

        for (p in mins) {
            val diff = nowMin - p
            if (diff in 0..24) return AdhkarMode.AFTER_PRAYER
        }
        val fajr = mins[0]
        val dhuhr = mins[1]
        val isha = mins[4]
        return when {
            nowMin in fajr until dhuhr -> AdhkarMode.MORNING
            nowMin >= isha || nowMin < fajr -> AdhkarMode.EVENING
            else -> AdhkarMode.AFTER_PRAYER
        }
    }

    data class LocationConfig(
        val lat: Double,
        val lng: Double,
        val tzHours: Double,
        val cityLabel: String,
        val shortCity: String,
        val method: String,
        val madhab: String,
    )

    data class DaySchedule(
        val year: Int,
        val month: Int,
        val day: Int,
        val hijriYear: Int,
        val hijriMonth: Int,
        val hijriDay: Int,
        /** Minutes from midnight in target timezone: [Fajr, Dhuhr, Asr, Maghrib, Isha]. */
        val minutes: IntArray,
        /** Epoch milliseconds for each of the 5 prayers in UTC. */
        val epochMillis: LongArray,
    )

    fun loadConfig(context: Context): LocationConfig {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val lat = prefs.getFloat("lat", 21.4225f).toDouble()
        val lng = prefs.getFloat("lng", 39.8262f).toDouble()
        val useDeviceTz = prefs.getBoolean("use_device_tz", false)
        val deviceTzHours = TimeZone.getDefault().getOffset(System.currentTimeMillis()) / 3600000.0
        val tz = if (useDeviceTz) deviceTzHours else prefs.getFloat("utc_offset", 3.0f).toDouble()
        val text = AppLanguage.localized(context)
        val cityLabel = prefs.getString("city_label", null)
            ?: text.getString(R.string.default_city)
        val shortCity = cityLabel.substringBefore("·").trim()
        val method = prefs.getString("method", "ummAlQura") ?: "ummAlQura"
        val madhab = prefs.getString("madhab", "shafi") ?: "shafi"
        return LocationConfig(lat, lng, tz, cityLabel, shortCity, method, madhab)
    }

    fun saveConfig(
        context: Context,
        lat: Double,
        lng: Double,
        utcOffsetHours: Double,
        useDeviceTz: Boolean,
        cityLabel: String,
        methodKey: String,
        madhabKey: String,
    ) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putFloat("lat", lat.toFloat())
            .putFloat("lng", lng.toFloat())
            .putFloat("utc_offset", utcOffsetHours.toFloat())
            .putBoolean("use_device_tz", useDeviceTz)
            .putString("city_label", cityLabel)
            .putString("method", methodKey)
            .putString("madhab", madhabKey)
            .apply()
    }

    /** Current minute-of-day in the configured city's timezone. */
    fun nowMinutesInCity(config: LocationConfig, utcNowMs: Long = System.currentTimeMillis()): Int {
        val cityCal = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            timeInMillis = utcNowMs + (config.tzHours * 3600000.0).toLong()
        }
        return cityCal.get(Calendar.HOUR_OF_DAY) * 60 + cityCal.get(Calendar.MINUTE)
    }

    /** Computes today's (dayOffset = 0) or tomorrow's (dayOffset = 1) 5 prayer times. */
    fun computeDay(
        config: LocationConfig,
        dayOffset: Int = 0,
        utcNowMs: Long = System.currentTimeMillis(),
    ): DaySchedule {
        val tzMs = (config.tzHours * 3600000.0).toLong()
        val cityCal = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            timeInMillis = utcNowMs + tzMs
            if (dayOffset != 0) add(Calendar.DAY_OF_YEAR, dayOffset)
        }
        val year = cityCal.get(Calendar.YEAR)
        val month = cityCal.get(Calendar.MONTH) + 1
        val day = cityCal.get(Calendar.DAY_OF_MONTH)
        val (hYear, hMonth, hDay) = gregorianToHijri(year, month, day)

        val mins = computeMinutes(
            year, month, day,
            config.lat, config.lng, config.tzHours,
            config.method, config.madhab, hMonth,
        )

        // Start of day (00:00) in target city's timezone, converted back to UTC epoch millis
        val dayStartCity = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(year, month - 1, day, 0, 0, 0)
        }
        val dayStartUtcMs = dayStartCity.timeInMillis - tzMs
        val epochs = LongArray(5) { i -> dayStartUtcMs + mins[i] * 60_000L }

        return DaySchedule(year, month, day, hYear, hMonth, hDay, mins, epochs)
    }

    fun format12h(text: Context, totalMin: Int): String {
        val wrapped = ((totalMin % 1440) + 1440) % 1440
        val h24 = wrapped / 60
        val m = wrapped % 60
        val h12 = if (h24 % 12 == 0) 12 else h24 % 12
        val suf = text.getString(if (h24 >= 12) R.string.time_pm else R.string.time_am)
        val mm = if (m < 10) "0$m" else "$m"
        return "$h12:$mm $suf"
    }

    private fun degToRad(d: Double) = d * PI / 180.0
    private fun radToDeg(r: Double) = r * 180.0 / PI

    private fun fixAngle(a: Double): Double {
        var r = a % 360.0
        if (r < 0) r += 360.0
        return r
    }

    private fun fixHour(h: Double): Double {
        var r = h % 24.0
        if (r < 0) r += 24.0
        return r
    }

    fun gregorianToHijri(y: Int, m: Int, d: Int): Triple<Int, Int, Int> {
        val jd = ((1461 * (y + 4800 + ((m - 14) / 12))) / 4) +
            ((367 * (m - 2 - 12 * ((m - 14) / 12))) / 12) -
            ((3 * ((y + 4900 + ((m - 14) / 12)) / 100)) / 4) +
            d - 32075
        var l = jd - 1948440 + 10632
        val n = (l - 1) / 10631
        l = l - 10631 * n + 354
        val j = ((10985 - l) / 5316) * ((50 * l) / 17719) +
            (l / 5670) * ((43 * l) / 15238)
        l = l - ((30 - j) / 15) * ((17719 * j) / 50) -
            (j / 16) * ((15238 * j) / 43) + 29
        val hMonth = (24 * l) / 709
        val hDay = l - (709 * hMonth) / 24
        val hYear = 30 * n + j - 30
        return Triple(hYear, hMonth, hDay)
    }

    private fun julianDate(year: Int, month: Int, day: Int): Double {
        var y = year
        var m = month
        if (m <= 2) {
            y -= 1
            m += 12
        }
        val a = floor(y / 100.0)
        val b = 2 - a + floor(a / 4.0)
        return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + day + b - 1524.5
    }

    private fun solarPosition(jd: Double): Pair<Double, Double> {
        val d = jd - 2451545.0
        val g = fixAngle(357.529 + 0.98560028 * d)
        val q = fixAngle(280.459 + 0.98564736 * d)
        val l = fixAngle(q + 1.915 * sin(degToRad(g)) + 0.020 * sin(degToRad(2 * g)))
        val e = 23.439 - 0.00000036 * d
        val ra = radToDeg(atan2(cos(degToRad(e)) * sin(degToRad(l)), cos(degToRad(l)))) / 15.0
        val decl = radToDeg(asin(sin(degToRad(e)) * sin(degToRad(l))))
        var eqt = q / 15.0 - fixHour(ra)
        if (eqt > 12.0) eqt -= 24.0
        if (eqt < -12.0) eqt += 24.0
        return Pair(decl, eqt)
    }

    private fun solarNoon(jdBase: Double, approxH: Double, lng: Double, tz: Double): Double {
        val (_, eqt) = solarPosition(jdBase + (approxH - tz) / 24.0)
        return 12.0 + tz - (lng / 15.0) - eqt
    }

    private fun hourAngle(
        jdBase: Double,
        approxH: Double,
        lat: Double,
        tz: Double,
        altDeg: Double,
    ): Double? {
        val (decl, _) = solarPosition(jdBase + (approxH - tz) / 24.0)
        val latR = degToRad(lat)
        val declR = degToRad(decl)
        val altR = degToRad(altDeg)
        val denom = cos(latR) * cos(declR)
        if (abs(denom) < 1e-9) return null
        val cosH = (sin(altR) - sin(latR) * sin(declR)) / denom
        if (cosH < -1.0 || cosH > 1.0) return null
        return radToDeg(acos(cosH)) / 15.0
    }

    fun computeMinutes(
        year: Int,
        month: Int,
        day: Int,
        lat: Double,
        lng: Double,
        tz: Double,
        method: String,
        madhab: String,
        hijriMonth: Int,
    ): IntArray {
        val fajrAngle = when (method) {
            "egypt" -> 19.5
            "isna" -> 15.0
            "kemenag" -> 20.0
            "mwl", "karachi", "diyanet" -> 18.0
            else -> 18.5
        }
        val ishaAngle: Double? = when (method) {
            "ummAlQura" -> null
            "egypt" -> 17.5
            "karachi", "kemenag" -> 18.0
            "isna" -> 15.0
            else -> 17.0
        }
        val shadow = if (madhab == "hanafi") 2.0 else 1.0
        val jdBase = julianDate(year, month, day)

        var fajrH = 5.0
        var sunriseH = 6.0
        var dhuhrH = 12.0
        var asrH = 15.0
        var maghribH = 18.0
        var ishaH = 19.5

        repeat(2) {
            dhuhrH = solarNoon(jdBase, dhuhrH, lng, tz)
            val srHa = hourAngle(jdBase, sunriseH, lat, tz, -0.8333) ?: 6.0
            sunriseH = solarNoon(jdBase, sunriseH, lng, tz) - srHa
            val ssHa = hourAngle(jdBase, maghribH, lat, tz, -0.8333) ?: 6.0
            maghribH = solarNoon(jdBase, maghribH, lng, tz) + ssHa

            val (declA, _) = solarPosition(jdBase + (asrH - tz) / 24.0)
            val asrAlt = radToDeg(atan(1.0 / (shadow + tan(abs(degToRad(lat) - degToRad(declA))))))
            val asrHa = hourAngle(jdBase, asrH, lat, tz, asrAlt) ?: 3.5
            asrH = solarNoon(jdBase, asrH, lng, tz) + asrHa

            val nightDur = fixHour(sunriseH - maghribH)
            val fHa = hourAngle(jdBase, fajrH, lat, tz, -fajrAngle)
            fajrH = if (fHa != null) solarNoon(jdBase, fajrH, lng, tz) - fHa
            else sunriseH - (nightDur * fajrAngle / 60.0)

            ishaH = if (ishaAngle == null) {
                maghribH + (if (hijriMonth == 9) 2.0 else 1.5)
            } else {
                val iHa = hourAngle(jdBase, ishaH, lat, tz, -ishaAngle)
                if (iHa != null) solarNoon(jdBase, ishaH, lng, tz) + iHa
                else maghribH + (nightDur * ishaAngle / 60.0)
            }
        }

        return intArrayOf(
            (fajrH * 60.0).roundToInt(),
            ((dhuhrH + 1.0 / 60.0) * 60.0).roundToInt(),
            (asrH * 60.0).roundToInt(),
            ((maghribH + 1.0 / 60.0) * 60.0).roundToInt(),
            (ishaH * 60.0).roundToInt(),
        )
    }
}
