package com.umrahduas.umrah_duas.watch

import com.umrahduas.umrah_duas.PrayerTimeEngine
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.OffsetDateTime

class PrayerMomentTest {
    private val makkah = PrayerTimeEngine.LocationConfig(
        lat = 21.4225, lng = 39.8262, tzHours = 3.0,
        cityLabel = "Makkah", shortCity = "Makkah", method = "ummAlQura", madhab = "shafi",
    )

    private fun ms(iso: String) = OffsetDateTime.parse(iso).toInstant().toEpochMilli()

    @Test
    fun `the next prayer follows the day`() {
        val hours = listOf("03:00" to 0, "10:00" to 1, "13:30" to 2, "16:30" to 3, "18:30" to 4)
        for ((time, prayer) in hours) {
            val moment = PrayerMoment.at(makkah, ms("2026-12-27T$time:00+03:00"))
            assertEquals(time, prayer, moment.next)
            assertEquals(moment.day.minutes[prayer], moment.nextMinutes)
        }
    }

    @Test
    fun `after Isha the next prayer is tomorrow's Fajr`() {
        val now = ms("2026-12-27T22:00:00+03:00")
        val moment = PrayerMoment.at(makkah, now)
        assertEquals(0, moment.next)
        assertTrue(moment.nextAtMs > ms("2026-12-28T00:00:00+03:00"))
        assertEquals(27, moment.day.day)
        assertEquals(22 * 60, moment.nowMinutes)
    }

    @Test
    fun `the time left is rounded up and moves on when the prayer comes in`() {
        val at = PrayerMoment.at(makkah, ms("2026-12-27T10:00:00+03:00")).nextAtMs
        assertEquals(1, PrayerMoment.at(makkah, at - 1).minutesLeft)
        assertEquals(2, PrayerMoment.at(makkah, at - 60_001).minutesLeft)
        assertEquals(2, PrayerMoment.at(makkah, at).next)
    }

    @Test
    fun `the user's own corrections move the next prayer`() {
        val now = ms("2026-12-27T10:00:00+03:00")
        val later = makkah.copy(adjustments = listOf(0, 10, 0, 0, 0))
        assertEquals(
            PrayerMoment.at(makkah, now).minutesLeft + 10,
            PrayerMoment.at(later, now).minutesLeft,
        )
    }

    @Test
    fun `in a northern summer Isha after midnight is still the next prayer`() {
        val paris = makkah.copy(lat = 48.85, lng = 2.35, tzHours = 2.0, method = "mwl")
        val moment = PrayerMoment.at(paris, ms("2026-06-21T23:30:00+02:00"))
        assertEquals(4, moment.next)
        assertTrue(moment.nextMinutes > 1440)
        assertTrue(moment.minutesLeft in 1..180)
    }

    @Test
    fun `noon is at the top of the ring and midnight at the bottom`() {
        assertEquals(270f, PrayerMoment.ringAngle(720), 0f)
        assertEquals(90f, PrayerMoment.ringAngle(0), 0f)
        assertEquals(90f, PrayerMoment.ringAngle(1440), 0f)
    }
}
