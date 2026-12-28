package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.InsetDrawable
import android.graphics.drawable.RippleDrawable
import android.util.TypedValue
import android.view.Gravity
import android.widget.Button

/** At least 48 dp to touch, a little less to see. */
class PillButton(context: Context, filled: Boolean) : Button(context, null, 0, 0) {
    init {
        val inset = context.dp(4f).toInt()
        val shape = GradientDrawable().apply {
            cornerRadius = context.dp(48f)
            setColor(if (filled) Palette.GOLD_DEEP else Palette.SURFACE)
        }
        background = RippleDrawable(
            ColorStateList.valueOf(Palette.GOLD),
            InsetDrawable(shape, 0, inset, 0, inset),
            null,
        )
        minimumHeight = context.dp(48f).toInt()
        minimumWidth = context.dp(48f).toInt()
        val side = context.dp(16f).toInt()
        setPadding(side, 0, side, 0)
        gravity = Gravity.CENTER
        maxLines = 1
        isAllCaps = false
        isClickable = true
        isFocusable = true
        setTextColor(Palette.TEXT)
        typeface = Typeface.create(Typeface.DEFAULT, 600, false)
    }

    /** Shrinks a long label to the button's greatest width instead of cutting it. */
    fun label(text: String) {
        val full = context.sp(15f)
        setTextSize(TypedValue.COMPLEX_UNIT_PX, full)
        val room = (maxWidth - paddingLeft - paddingRight).toFloat()
        val wide = paint.measureText(text)
        if (wide > room) setTextSize(TypedValue.COMPLEX_UNIT_PX, full * room / wide * 0.98f)
        this.text = text
    }
}
