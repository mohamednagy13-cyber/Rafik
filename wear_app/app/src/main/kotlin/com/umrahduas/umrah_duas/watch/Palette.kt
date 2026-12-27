package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.util.TypedValue

/** Kaaba Basalt Night from DESIGN.md, on the black that watches ask for. */
object Palette {
    const val BLACK = 0xFF000000.toInt()
    const val SURFACE = 0xFF162127.toInt()
    const val RING = 0xFF24353D.toInt()
    const val TEAL = 0xFF38B2A0.toInt()
    const val TEAL_DEEP = 0xFF133834.toInt()
    const val SANDSTONE = 0xFFD7AE76.toInt()
    const val SANDSTONE_LIGHT = 0xFFEBD0A4.toInt()
    const val TEXT = 0xFFEEF4F3.toInt()
    const val TEXT_QUIET = 0xFF90ACA8.toInt()
}

fun Context.dp(value: Float): Float =
    TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value, resources.displayMetrics)

fun Context.sp(value: Float): Float =
    TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, value, resources.displayMetrics)
