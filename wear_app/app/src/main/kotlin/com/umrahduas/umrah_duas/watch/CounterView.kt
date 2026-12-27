package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import com.umrahduas.umrah_duas.PrayerTimeEngine
import com.umrahduas.umrah_duas.R
import java.time.LocalTime

/**
 * Seven arcs that fill anticlockwise from the top, the way the Kaaba is walked round,
 * and the number of laps done. The whole screen is the button.
 */
class CounterView(context: Context) : RoundView(context) {
    private var rite = Rite.TAWAF
    private var laps = Laps()

    /** The wrist is down: thin grey lines, moved a little each minute to spare the screen. */
    var ambient = false
        set(value) {
            field = value
            invalidate()
        }

    init {
        accessibilityLiveRegion = ACCESSIBILITY_LIVE_REGION_POLITE
        isClickable = true
        isFocusable = true
        // Vibration tells the wearer; a click sound in the Haram would not help.
        isSoundEffectsEnabled = false
    }

    fun show(rite: Rite, laps: Laps) {
        this.rite = rite
        this.laps = laps
        contentDescription =
            context.getString(R.string.laps_spoken, context.riteName(rite), "${laps.done}")
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        val minute = System.currentTimeMillis() / 60_000L
        val shiftX = if (ambient) context.dp((minute % 3 - 1) * 2f) else 0f
        val shiftY = if (ambient) context.dp((minute / 3 % 3 - 1) * 2f) else 0f

        val box = ringBox(shiftX, shiftY)
        ringPaint.strokeCap = Paint.Cap.BUTT
        for (i in 0 until Laps.TOTAL) {
            val done = i < laps.done
            ringPaint.strokeWidth = when {
                !ambient -> ringStroke
                done -> context.dp(3f)
                else -> context.dp(1f)
            }
            ringPaint.color = when {
                ambient -> Palette.TEXT_QUIET
                done && laps.isComplete -> Palette.SANDSTONE
                done -> Palette.TEAL
                else -> Palette.RING
            }
            val step = 360f / Laps.TOTAL
            canvas.drawArc(box, -90f - GAP / 2f - i * step, -(step - GAP), false, ringPaint)
        }

        val h = height.toFloat()
        val name = context.riteName(rite)
        if (laps.isComplete) {
            val title = context.getString(R.string.rite_complete, name)
            line(canvas, title, h * 0.23f + shiftY, 19f, Palette.TEXT, 600, shiftX)
            line(
                canvas,
                context.getString(R.string.may_allah_accept),
                h * 0.355f + shiftY, 13f, Palette.TEXT_QUIET, 400, shiftX,
            )
        } else {
            val next = when {
                rite == Rite.SAI && laps.done % 2 == 0 -> R.string.safa_to_marwah
                rite == Rite.SAI -> R.string.marwah_to_safa
                laps.done == 0 -> R.string.tap_after_lap
                else -> R.string.of_seven
            }
            line(canvas, name, h * 0.18f + shiftY, 15f, Palette.TEXT_QUIET, 500, shiftX)
            line(
                canvas, laps.done.toString(), h * 0.41f + shiftY, 64f,
                if (ambient) Palette.TEXT_QUIET else Palette.TEXT,
                if (ambient) 300 else 600, shiftX,
            )
            line(canvas, context.getString(next), h * 0.63f + shiftY, 15f, Palette.TEXT_QUIET, 400, shiftX)
        }
        if (ambient) {
            val time = LocalTime.now()
            val clock = PrayerTimeEngine.format12h(context, time.hour * 60 + time.minute)
            line(canvas, clock, h * 0.81f + shiftY, 15f, Palette.TEXT_QUIET, 400, shiftX)
        }
    }

    private companion object {
        const val GAP = 7f
    }
}

fun Context.riteName(rite: Rite): String =
    getString(if (rite == Rite.TAWAF) R.string.tawaf else R.string.sai)
