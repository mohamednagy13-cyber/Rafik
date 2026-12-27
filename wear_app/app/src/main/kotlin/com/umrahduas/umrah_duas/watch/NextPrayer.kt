package com.umrahduas.umrah_duas.watch

import com.umrahduas.umrah_duas.PrayerTimeEngine
import com.umrahduas.umrah_duas.PrayerTimeEngine.DaySchedule
import com.umrahduas.umrah_duas.PrayerTimeEngine.LocationConfig

/** What the prayer screen shows at one moment, from the phone app's own engine. */
data class PrayerMoment(
    /** 0 Fajr, 1 Dhuhr, 2 Asr, 3 Maghrib, 4 Isha. */
    val next: Int,
    val nextAtMs: Long,
    /** Minutes from midnight in the city. */
    val nextMinutes: Int,
    val nowMinutes: Int,
    /** Rounded up, so that it never says 0 before the time has come. */
    val minutesLeft: Int,
    val day: DaySchedule,
) {
    companion object {
        fun at(config: LocationConfig, nowMs: Long): PrayerMoment {
            val (day, next) = PrayerTimeEngine.daysAround(config, nowMs)
                .flatMap { day -> day.epochMillis.indices.map { day to it } }
                .filter { (day, i) -> day.epochMillis[i] > nowMs }
                .minBy { (day, i) -> day.epochMillis[i] }
            val at = day.epochMillis[next]
            val cityMs = nowMs + (config.tzHours * 3_600_000.0).toLong()
            return PrayerMoment(
                next = next,
                nextAtMs = at,
                nextMinutes = day.minutes[next],
                nowMinutes = (Math.floorMod(cityMs, DAY_MS) / 60_000L).toInt(),
                minutesLeft = ((at - nowMs + 59_999L) / 60_000L).toInt(),
                day = PrayerTimeEngine.activeDay(config, nowMs),
            )
        }

        /**
         * Degrees on the 24-hour ring for Canvas, where 0 is three o'clock:
         * noon stands at the top and midnight at the bottom.
         */
        fun ringAngle(minutes: Int): Float = Math.floorMod(minutes, 1440) / 4f + 90f

        private const val DAY_MS = 86_400_000L
    }
}
