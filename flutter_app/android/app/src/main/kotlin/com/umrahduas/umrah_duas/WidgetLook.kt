package com.umrahduas.umrah_duas

import android.appwidget.AppWidgetManager
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Build
import android.os.SystemClock
import android.text.Layout
import android.text.StaticLayout
import android.text.TextDirectionHeuristics
import android.text.TextPaint
import android.text.TextUtils
import android.view.View
import android.widget.RemoteViews
import kotlin.math.ceil
import kotlin.math.max

/** What the home-screen widgets share: photographs, the app's fonts and the countdown. */
object WidgetLook {
    const val GOLD_INK = 0xFF1B1309.toInt()
    const val CREAM = 0xFFFBF3E0.toInt()

    const val HEADING_FONT = "ElMessiri-Bold.ttf"
    const val DUA_FONT = "Amiri-Regular.ttf"

    private val photos = intArrayOf(
        R.drawable.widget_photo_fajr,
        R.drawable.widget_photo_dhuhr,
        R.drawable.widget_photo_asr,
        R.drawable.widget_photo_maghrib,
        R.drawable.widget_photo_isha,
    )

    private val fonts = HashMap<String, Typeface>()

    /** Width and height in dp. */
    class Size(val width: Int, val height: Int)

    /** The size of a widget on an upright phone, or [usual] before the launcher says. */
    fun size(manager: AppWidgetManager, widgetId: Int, usual: Size): Size {
        val options = manager.getAppWidgetOptions(widgetId)
        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        return if (width > 0 && height > 0) Size(width, height) else usual
    }

    fun setDirection(context: Context, views: RemoteViews, root: Int) {
        val direction =
            if (AppLanguage.isRtl(context)) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR
        views.setInt(root, "setLayoutDirection", direction)
    }

    /** The photograph of a prayer, 0 for Fajr to 4 for Isha. */
    fun setPhoto(context: Context, views: RemoteViews, image: Int, prayer: Int, size: Size) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // The layout rounds the corners itself.
            views.setImageViewResource(image, photos[prayer])
        } else {
            views.setImageViewBitmap(image, roundedPhoto(context, photos[prayer], size))
        }
    }

    private fun roundedPhoto(context: Context, photo: Int, size: Size): Bitmap {
        val density = context.resources.displayMetrics.density
        val width = (size.width * density).toInt()
        val height = (size.height * density).toInt()
        val source = BitmapFactory.decodeResource(
            context.resources,
            photo,
            BitmapFactory.Options().apply { inScaled = false },
        )
        val scale = max(width / source.width.toFloat(), height / source.height.toFloat())
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        paint.shader = BitmapShader(source, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP).apply {
            setLocalMatrix(
                Matrix().apply {
                    setScale(scale, scale)
                    postTranslate(
                        (width - source.width * scale) / 2,
                        (height - source.height * scale) / 2,
                    )
                },
            )
        }
        val radius = context.resources.getDimension(R.dimen.widget_radius)
        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        Canvas(out).drawRoundRect(0f, 0f, width.toFloat(), height.toFloat(), radius, radius, paint)
        return out
    }

    /**
     * Text as a picture, because a launcher can't use the app's fonts. It gets
     * smaller, down to [smallest], until it fits, and only then ends in "…".
     */
    fun setText(
        context: Context,
        views: RemoteViews,
        image: Int,
        text: String,
        font: String,
        sizeSp: Float,
        smallest: Float,
        room: Size,
        shadow: Boolean = false,
        centered: Boolean = false,
    ) {
        views.setContentDescription(image, text)
        val metrics = context.resources.displayMetrics
        val width = max(1, (room.width * metrics.density).toInt())
        val height = max(1, (room.height * metrics.density).toInt())
        @Suppress("DEPRECATION")
        val perSp = metrics.scaledDensity
        val edge = if (shadow) 4 * metrics.density else 0f

        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = typeface(context, font)
            color = CREAM
            if (shadow) setShadowLayer(edge, 0f, metrics.density, 0x99000000.toInt())
        }
        val alignment =
            if (centered) Layout.Alignment.ALIGN_CENTER else Layout.Alignment.ALIGN_NORMAL
        fun lay(sp: Float, maxLines: Int = Int.MAX_VALUE): StaticLayout {
            paint.textSize = sp * perSp
            return StaticLayout.Builder.obtain(text, 0, text.length, paint, width)
                .setAlignment(alignment)
                .setTextDirection(TextDirectionHeuristics.FIRSTSTRONG_LTR)
                .setIncludePad(true)
                .setMaxLines(maxLines)
                .setEllipsize(if (maxLines == Int.MAX_VALUE) null else TextUtils.TruncateAt.END)
                .build()
        }

        var sp = sizeSp
        var layout = lay(sp)
        while (layout.height > height && sp > smallest) {
            sp = max(smallest, sp - 0.5f)
            layout = lay(sp)
        }
        if (layout.height > height) {
            val lines = (0 until layout.lineCount).count { layout.getLineBottom(it) <= height }
            layout = lay(sp, max(1, lines))
        }

        // Only as wide as the words, so that the layout can align the picture.
        val used = (0 until layout.lineCount).maxOf { layout.getLineWidth(it) }
        val left = (0 until layout.lineCount).minOf { layout.getLineLeft(it) }
        val bitmap = Bitmap.createBitmap(
            max(1, ceil(used + 2 * edge).toInt()),
            max(1, layout.height),
            Bitmap.Config.ARGB_8888,
        )
        bitmap.density = metrics.densityDpi
        Canvas(bitmap).run {
            translate(edge - left, 0f)
            layout.draw(this)
        }
        views.setImageViewBitmap(image, bitmap)
    }

    private fun typeface(context: Context, font: String): Typeface = synchronized(fonts) {
        fonts.getOrPut(font) {
            try {
                Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/$font")
            } catch (_: RuntimeException) {
                Typeface.DEFAULT_BOLD
            }
        }
    }

    /** Counts down to [untilMs]. The launcher runs it, so the widget needs no updates. */
    fun setCountdown(views: RemoteViews, chronometer: Int, untilMs: Long, nowMs: Long) {
        val base = SystemClock.elapsedRealtime() + untilMs - nowMs
        views.setChronometerCountDown(chronometer, true)
        views.setChronometer(chronometer, base, null, true)
    }
}
