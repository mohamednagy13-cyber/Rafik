package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.graphics.Typeface
import android.util.TypedValue
import android.view.Gravity
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import com.umrahduas.umrah_duas.PrayerTimeEngine
import com.umrahduas.umrah_duas.R

/** Everything on the first page, top to bottom. */
class HomePage(context: Context, onCount: (Rite) -> Unit) : LinearLayout(context) {
    private val dial = PrayerDialView(context)
    private var suggested = Rite.TAWAF
    private val dialButton = PillButton(context, filled = true).apply {
        setOnClickListener { onCount(suggested) }
    }
    private val date = text(14f, Palette.TEXT_QUIET).apply { gravity = Gravity.CENTER }
    private val rows = List(5) { TimeRow(context) }
    private val tawafButton = PillButton(context, filled = false).apply {
        setOnClickListener { onCount(Rite.TAWAF) }
    }
    private val saiButton = PillButton(context, filled = false).apply {
        setOnClickListener { onCount(Rite.SAI) }
    }
    private val hint = text(13f, Palette.TEXT_QUIET).apply {
        gravity = Gravity.CENTER
        setText(R.string.open_phone_app)
    }

    init {
        orientation = VERTICAL
        gravity = Gravity.CENTER_HORIZONTAL
        val screen = resources.displayMetrics
        val first = FrameLayout(context)
        first.addView(dial, FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT))
        first.addView(
            dialButton,
            FrameLayout.LayoutParams(
                WRAP_CONTENT, WRAP_CONTENT, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL,
            ).apply { bottomMargin = (screen.heightPixels * 0.11f).toInt() },
        )
        dialButton.maxWidth = (screen.widthPixels * 0.58f).toInt()
        addView(first, LayoutParams(MATCH_PARENT, screen.heightPixels))

        val side = (screen.widthPixels * 0.12f).toInt()
        fun below(view: android.view.View, top: Float, height: Int = WRAP_CONTENT) = addView(
            view,
            LayoutParams(MATCH_PARENT, height).apply {
                setMargins(side, context.dp(top).toInt(), side, 0)
            },
        )
        below(date, 8f)
        rows.forEachIndexed { i, row -> below(row, if (i == 0) 8f else 0f) }
        below(tawafButton, 12f)
        below(saiButton, 0f)
        below(hint, 10f)
        // Lets the last line rise clear of the curved edge.
        setPadding(0, 0, 0, (screen.heightPixels * 0.22f).toInt())
    }

    fun show(moment: PrayerMoment, city: String, tawaf: Laps, sai: Laps, synced: Boolean) {
        dial.show(moment, city)

        suggested = Laps.suggested(tawaf, sai)
        val current = if (suggested == Rite.TAWAF) tawaf else sai
        dialButton.label(
            if (current.inProgress) progress(suggested, current)
            else context.getString(R.string.count_rite, context.riteName(suggested)),
        )

        val day = moment.day
        date.text = context.getString(
            R.string.prayer_hijri_date,
            day.hijriDay.toString(),
            resources.getStringArray(R.array.hijri_months)[day.hijriMonth - 1],
            day.hijriYear.toString(),
        )
        val names = resources.getStringArray(R.array.prayer_names)
        rows.forEachIndexed { i, row ->
            row.show(
                names[i],
                PrayerTimeEngine.format12h(context, day.minutes[i]),
                isNext = day.epochMillis[i] == moment.nextAtMs,
            )
        }
        tawafButton.label(progress(Rite.TAWAF, tawaf))
        saiButton.label(progress(Rite.SAI, sai))
        hint.visibility = if (synced) GONE else VISIBLE
    }

    private fun progress(rite: Rite, laps: Laps) = if (laps.done == 0) context.riteName(rite)
        else context.getString(R.string.rite_progress, context.riteName(rite), "${laps.done}")

    private fun text(sizeSp: Float, color: Int) = TextView(context).apply {
        setTextSize(TypedValue.COMPLEX_UNIT_SP, sizeSp)
        setTextColor(color)
        typeface = Typeface.DEFAULT
    }

    private class TimeRow(context: Context) : LinearLayout(context) {
        private val name = TextView(context)
        private val time = TextView(context)

        init {
            setPadding(0, context.dp(5f).toInt(), 0, context.dp(5f).toInt())
            addView(name, LayoutParams(0, WRAP_CONTENT, 1f))
            addView(time)
            for (view in listOf(name, time)) view.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
        }

        fun show(prayer: String, at: String, isNext: Boolean) {
            name.text = prayer
            time.text = at
            val face = Typeface.create(Typeface.DEFAULT, if (isNext) 600 else 400, false)
            for (view in listOf(name, time)) {
                view.typeface = face
                view.setTextColor(if (isNext) Palette.SANDSTONE_LIGHT else Palette.TEXT)
            }
        }
    }
}
