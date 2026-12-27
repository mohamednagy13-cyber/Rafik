package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.view.View
import kotlin.math.abs
import kotlin.math.min
import kotlin.math.sqrt

/** Text lines and ring arcs that stay inside the ring, on round and square screens alike. */
abstract class RoundView(context: Context) : View(context) {
    protected val ringPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
    protected val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { textAlign = Paint.Align.CENTER }

    protected val ringStroke = context.dp(6f)

    protected fun ringBox(shiftX: Float = 0f, shiftY: Float = 0f): RectF {
        val r = min(width, height) / 2f - context.dp(5f) - ringStroke / 2f
        val cx = width / 2f + shiftX
        val cy = height / 2f + shiftY
        return RectF(cx - r, cy - r, cx + r, cy + r)
    }

    /** One line centred on [cy]; long words shrink until they fit inside the ring. */
    protected fun line(
        canvas: Canvas,
        text: String,
        cy: Float,
        sizeSp: Float,
        color: Int,
        weight: Int = 400,
        shiftX: Float = 0f,
    ) {
        textPaint.color = color
        textPaint.typeface = Typeface.create(Typeface.DEFAULT, weight, false)
        textPaint.textSize = context.sp(sizeSp)
        val room = roomAt(cy, textPaint.textSize / 2f)
        val wide = textPaint.measureText(text)
        if (wide > room) textPaint.textSize *= room / wide
        val metrics = textPaint.fontMetrics
        canvas.drawText(
            text,
            width / 2f + shiftX,
            cy - (metrics.ascent + metrics.descent) / 2f,
            textPaint,
        )
    }

    private fun roomAt(cy: Float, half: Float): Float {
        val inner = min(width, height) / 2f - context.dp(15f)
        val away = abs(cy - height / 2f) + half
        return 2f * sqrt((inner * inner - away * away).coerceAtLeast(1f))
    }
}
