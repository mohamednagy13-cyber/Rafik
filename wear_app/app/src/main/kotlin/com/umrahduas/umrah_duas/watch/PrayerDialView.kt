package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import com.umrahduas.umrah_duas.PrayerTimeEngine
import com.umrahduas.umrah_duas.R
import kotlin.math.cos
import kotlin.math.sin

/**
 * The day as a ring: noon at the top, midnight at the bottom, a sandstone point at
 * each prayer. The teal arc runs from now to the next prayer and shortens as it nears.
 */
class PrayerDialView(context: Context) : RoundView(context) {
    private var moment: PrayerMoment? = null
    private var city = ""
    private var name = ""
    private var time = ""
    private var left = ""

    fun show(moment: PrayerMoment, city: String) {
        this.moment = moment
        this.city = city
        name = resources.getStringArray(R.array.prayer_names)[moment.next]
        time = PrayerTimeEngine.format12h(context, moment.nextMinutes)
        val hours = moment.minutesLeft / 60
        val minutes = moment.minutesLeft % 60
        left = if (hours > 0) context.getString(R.string.in_hours_minutes, "$hours", "$minutes")
        else context.getString(R.string.in_minutes, "$minutes")
        contentDescription = "$name, $time, $left. $city"
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        val m = moment ?: return
        val box = ringBox()

        ringPaint.strokeWidth = ringStroke
        ringPaint.strokeCap = Paint.Cap.ROUND
        ringPaint.color = Palette.RING
        canvas.drawOval(box, ringPaint)

        val now = PrayerMoment.ringAngle(m.nowMinutes)
        val sweep = Math.floorMod(m.nextMinutes - m.nowMinutes, 1440) / 4f
        ringPaint.color = Palette.TEAL
        canvas.drawArc(box, now, sweep, false, ringPaint)

        for (i in m.day.minutes.indices) {
            point(canvas, PrayerMoment.ringAngle(m.day.minutes[i]), 3f, Palette.SANDSTONE)
        }
        point(canvas, PrayerMoment.ringAngle(m.nextMinutes), 7f, Palette.BLACK)
        point(canvas, PrayerMoment.ringAngle(m.nextMinutes), 5f, Palette.SANDSTONE_LIGHT)
        point(canvas, now, 7f, Palette.BLACK)
        point(canvas, now, 4.5f, Palette.TEXT)

        val h = height.toFloat()
        line(canvas, city, h * 0.17f, 13f, Palette.TEXT_QUIET)
        line(canvas, name, h * 0.32f, 28f, Palette.TEXT, weight = 600)
        line(canvas, time, h * 0.46f, 20f, Palette.SANDSTONE_LIGHT, weight = 500)
        line(canvas, left, h * 0.575f, 14f, Palette.TEXT_QUIET)
    }

    private fun point(canvas: Canvas, degrees: Float, radiusDp: Float, color: Int) {
        val box = ringBox()
        val a = Math.toRadians(degrees.toDouble())
        dotPaint.color = color
        canvas.drawCircle(
            box.centerX() + box.width() / 2f * cos(a).toFloat(),
            box.centerY() + box.height() / 2f * sin(a).toFloat(),
            context.dp(radiusDp),
            dotPaint,
        )
    }
}
