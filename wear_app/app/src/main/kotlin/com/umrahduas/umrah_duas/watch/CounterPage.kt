package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.view.Gravity
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.widget.FrameLayout
import com.umrahduas.umrah_duas.R

/** The counter, with Undo at the foot and the next thing to do once it is complete. */
class CounterPage(
    context: Context,
    onLap: () -> Unit,
    onUndo: () -> Unit,
    onNext: () -> Unit,
) : FrameLayout(context) {
    private val counter = CounterView(context).apply { setOnClickListener { onLap() } }
    private val undo = PillButton(context, filled = false).apply {
        setOnClickListener { onUndo() }
    }
    private val next = PillButton(context, filled = true).apply { setOnClickListener { onNext() } }

    private var laps = Laps()

    var ambient = false
        set(value) {
            field = value
            counter.ambient = value
            showButtons()
        }

    init {
        setBackgroundColor(Palette.BLACK)
        val screen = resources.displayMetrics
        addView(counter, LayoutParams(MATCH_PARENT, MATCH_PARENT))
        addView(
            next,
            LayoutParams(WRAP_CONTENT, WRAP_CONTENT, Gravity.TOP or Gravity.CENTER_HORIZONTAL)
                .apply { topMargin = (screen.heightPixels * 0.43f).toInt() },
        )
        addView(
            undo,
            LayoutParams(WRAP_CONTENT, WRAP_CONTENT, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL)
                .apply { bottomMargin = (screen.heightPixels * 0.075f).toInt() },
        )
        next.maxWidth = (screen.widthPixels * 0.8f).toInt()
        undo.maxWidth = (screen.widthPixels * 0.5f).toInt()
        undo.label(context.getString(R.string.undo))
    }

    fun show(rite: Rite, laps: Laps) {
        this.laps = laps
        counter.show(rite, laps)
        next.label(context.getString(if (rite == Rite.TAWAF) R.string.start_sai else R.string.start_again))
        showButtons()
    }

    /** In ambient mode, for the clock. */
    fun redraw() = counter.invalidate()

    private fun showButtons() {
        undo.visibility = if (laps.done > 0 && !ambient) VISIBLE else GONE
        next.visibility = if (laps.isComplete && !ambient) VISIBLE else GONE
    }
}
