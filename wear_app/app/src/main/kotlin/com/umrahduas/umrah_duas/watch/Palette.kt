package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.util.TypedValue

/** The black and gold night from DESIGN.md, on the black that watches ask for. */
object Palette {
    const val BLACK = 0xFF000000.toInt()
    const val SURFACE = 0xFF1C1813.toInt()
    const val RING = 0xFF3D3324.toInt()
    const val GOLD = 0xFFDDB669.toInt()
    const val GOLD_DEEP = 0xFF3A2C14.toInt()
    const val PALE_GOLD = 0xFFF0D59B.toInt()
    const val CREAM = 0xFFFBEFD2.toInt()
    const val TEXT = 0xFFF7F0E1.toInt()
    const val TEXT_QUIET = 0xFFB3A892.toInt()
}

fun Context.dp(value: Float): Float =
    TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value, resources.displayMetrics)

fun Context.sp(value: Float): Float =
    TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, value, resources.displayMetrics)
