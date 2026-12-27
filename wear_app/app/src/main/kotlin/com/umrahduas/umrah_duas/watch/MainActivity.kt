package com.umrahduas.umrah_duas.watch

import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.ScrollView
import com.umrahduas.umrah_duas.PrayerTimeEngine
import com.umrahduas.umrah_duas.R

/** The next prayer on the first screen; today's times and both counters below it. */
class MainActivity : WatchActivity() {
    private lateinit var page: HomePage
    private val laps by lazy { LapStore(this) }
    private val handler = Handler(Looper.getMainLooper())
    private val everyMinute = object : Runnable {
        override fun run() {
            refresh()
            handler.postDelayed(this, 60_000L - System.currentTimeMillis() % 60_000L)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        setTheme(R.style.WatchTheme)
        super.onCreate(savedInstanceState)
        page = HomePage(this, ::openCounter)
        setContentView(
            ScrollView(this).apply {
                setBackgroundColor(Palette.BLACK)
                isVerticalScrollBarEnabled = true
                overScrollMode = View.OVER_SCROLL_NEVER
                addView(page)
                // The crown scrolls whichever view has the focus.
                isFocusableInTouchMode = true
                requestFocus()
            },
        )
    }

    override fun onResume() {
        super.onResume()
        handler.removeCallbacks(everyMinute)
        everyMinute.run()
        PhoneSettings.fetch(this) {
            if (!isDestroyed && !recreateIfLanguageChanged()) refresh()
        }
    }

    override fun onPause() {
        handler.removeCallbacks(everyMinute)
        super.onPause()
    }

    private fun refresh() {
        val config = PrayerTimeEngine.loadConfig(this)
        val now = System.currentTimeMillis()
        page.show(
            PrayerMoment.at(config, now),
            config.shortCity,
            tawaf = laps.load(Rite.TAWAF, now),
            sai = laps.load(Rite.SAI, now),
            synced = PhoneSettings.isSynced(this),
        )
    }

    private fun openCounter(rite: Rite) {
        // Choosing a finished count starts the next one.
        if (laps.load(rite).isComplete) laps.save(rite, Laps())
        startActivity(
            Intent(this, CounterActivity::class.java)
                .putExtra(CounterActivity.EXTRA_RITE, rite.name),
        )
    }
}
