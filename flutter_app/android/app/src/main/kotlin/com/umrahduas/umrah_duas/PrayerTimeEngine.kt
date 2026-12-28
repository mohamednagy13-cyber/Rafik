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
    private const val AFTER_PRAYER_MS = 25 * 60_000L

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
        return adhkarModeAt(activeDay(config, utcNowMs), utcNowMs)
    }

    fun adhkarModeAt(day: DaySchedule, utcNowMs: Long): AdhkarMode {
        val times = day.epochMillis // [Fajr, Dhuhr, Asr, Maghrib, Isha]
        return when {
            times.any { utcNowMs >= it && utcNowMs < it + AFTER_PRAYER_MS } -> AdhkarMode.AFTER_PRAYER
            utcNowMs < times[0] || utcNowMs >= times[4] -> AdhkarMode.EVENING
            utcNowMs < times[1] -> AdhkarMode.MORNING
            else -> AdhkarMode.AFTER_PRAYER
        }
    }

    /**
     * The prayer day that this moment belongs to: the calendar day, except that in
     * northern summers Isha can fall after midnight and Fajr just before it. Yesterday
     * lasts until its Isha is over, and tomorrow starts at its Fajr. Same rule as
     * PrayerCalculator.activeSchedule in the app.
     */
    fun activeDay(config: LocationConfig, utcNowMs: Long = System.currentTimeMillis()): DaySchedule {
        val yesterday = computeDay(config, dayOffset = -1, utcNowMs = utcNowMs)
        if (utcNowMs < yesterday.epochMillis[4] + AFTER_PRAYER_MS) return yesterday
        val tomorrow = computeDay(config, dayOffset = 1, utcNowMs = utcNowMs)
        if (utcNowMs >= tomorrow.epochMillis[0]) return tomorrow
        return computeDay(config, dayOffset = 0, utcNowMs = utcNowMs)
    }

    /** The five prayers from yesterday to two days ahead, for [nextTime]. */
    fun daysAround(config: LocationConfig, utcNowMs: Long): List<DaySchedule> =
        (-1..2).map { computeDay(config, dayOffset = it, utcNowMs = utcNowMs) }

    /** The first time still to come that is [leadMs] before [prayer] on any of [days]. */
    fun nextTime(days: List<DaySchedule>, prayer: Int, leadMs: Long, utcNowMs: Long): Long =
        days.map { it.epochMillis[prayer] - leadMs }.first { it > utcNowMs + 10_000L }

    data class LocationConfig(
        val lat: Double,
        val lng: Double,
        val tzHours: Double,
        val cityLabel: String,
        val shortCity: String,
        val method: String,
        val madhab: String,
        /** Minutes the user added to [Fajr, Dhuhr, Asr, Maghrib, Isha]. */
        val adjustments: List<Int> = List(5) { 0 },
        /** Days the user added to the calculated Hijri date. */
        val hijriAdjustment: Int = 0,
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

    /** The prayer city keeps the device's own clock rather than a fixed offset. */
    fun usesDeviceTimeZone(context: Context): Boolean =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getBoolean("use_device_tz", false)

    fun loadConfig(context: Context): LocationConfig {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val lat = prefs.getFloat("lat", 21.4225f).toDouble()
        val lng = prefs.getFloat("lng", 39.8262f).toDouble()
        val useDeviceTz = usesDeviceTimeZone(context)
        val deviceTzHours = TimeZone.getDefault().getOffset(System.currentTimeMillis()) / 3600000.0
        val tz = if (useDeviceTz) deviceTzHours else prefs.getFloat("utc_offset", 3.0f).toDouble()
        val text = AppLanguage.localized(context)
        val cityLabel = prefs.getString("city_label", null)
            ?: text.getString(R.string.default_city)
        val shortCity = cityLabel.substringBefore("·").trim()
        val method = prefs.getString("method", "ummAlQura") ?: "ummAlQura"
        val madhab = prefs.getString("madhab", "shafi") ?: "shafi"
        val adjustments = List(5) { i -> prefs.getInt("adjust_$i", 0) }
        val hijriAdjustment = prefs.getInt("hijri_adjust", 0)
        return LocationConfig(
            lat, lng, tz, cityLabel, shortCity, method, madhab, adjustments, hijriAdjustment,
        )
    }

    fun saveHijriAdjustment(context: Context, days: Int) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putInt("hijri_adjust", days)
            .apply()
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
        adjustments: List<Int>,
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
            .apply {
                for (i in 0 until 5) putInt("adjust_$i", adjustments.getOrElse(i) { 0 })
            }
            .apply()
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
        val (hYear, hMonth, hDay) = gregorianToHijri(year, month, day, config.hijriAdjustment)

        val mins = computeMinutes(
            year, month, day,
            config.lat, config.lng, config.tzHours,
            config.method, config.madhab, hMonth,
        )
        for (i in mins.indices) mins[i] += config.adjustments[i]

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

    /**
     * The Umm al-Qura calendar from 1 Muharram 1440. Each number is a year, with
     * Muharram in the highest of its 12 bits and a set bit for a month of 30 days.
     * The same list as umm_al_qura.dart, which says where it comes from.
     */
    private const val UMM_AL_QURA_FIRST_YEAR = 1440
    private const val UMM_AL_QURA_FIRST_DAY = 2458373
    private val UMM_AL_QURA_LONG_MONTHS = intArrayOf(
        0x5D4, 0xADA, 0x55A, 0xAAB, 0x595, 0x749, 0x764, 0xBAA,
        0x5B5, 0x2B6, 0xA56, 0xE4D, 0xB25, 0xB52, 0xB6A, 0x5AD,
        0x2AE, 0x92F, 0x497, 0x64B, 0x6A5, 0x6AC, 0xAD6, 0x55D,
        0x49D, 0xA4D, 0xD16, 0xD95, 0x5AA, 0x5B5, 0x2DA, 0x95B,
        0x4AD, 0x595, 0x6CA, 0x6E4, 0xAEA, 0x4F5, 0x2B6, 0x956,
        0xAAA, 0xB54, 0xBD2, 0x5D9, 0x2EA, 0x96D, 0x4AD, 0xA95,
        0xB4A, 0xBA5, 0x5B2, 0x9B5, 0x4D6, 0xA97, 0x547, 0x693,
        0x749, 0xB55, 0x56A, 0xA6B, 0x52B,
    )

    /** The Umm al-Qura date of a Julian day number, or null outside the list. */
    private fun ummAlQuraDate(jdn: Int): Triple<Int, Int, Int>? {
        var day = jdn - UMM_AL_QURA_FIRST_DAY + 1
        if (day < 1) return null
        UMM_AL_QURA_LONG_MONTHS.forEachIndexed { i, months ->
            for (month in 1..12) {
                val length = 29 + ((months shr (12 - month)) and 1)
                if (day <= length) return Triple(UMM_AL_QURA_FIRST_YEAR + i, month, day)
                day -= length
            }
        }
        return null
    }

    /** The Umm al-Qura date, or the arithmetic one for years outside its list. */
    fun gregorianToHijri(y: Int, m: Int, d: Int, adjustment: Int = 0): Triple<Int, Int, Int> {
        val jd = ((1461 * (y + 4800 + ((m - 14) / 12))) / 4) +
            ((367 * (m - 2 - 12 * ((m - 14) / 12))) / 12) -
            ((3 * ((y + 4900 + ((m - 14) / 12)) / 100)) / 4) +
            d - 32075 + adjustment
        ummAlQuraDate(jd)?.let { return it }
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
