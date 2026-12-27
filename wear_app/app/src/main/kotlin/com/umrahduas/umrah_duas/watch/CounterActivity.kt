package com.umrahduas.umrah_duas.watch

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import androidx.activity.result.contract.ActivityResultContracts
import androidx.wear.ambient.AmbientLifecycleObserver
import com.umrahduas.umrah_duas.R

/** Counts the seven laps of Tawaf or Sa'i, and stays on the wrist between laps. */
class CounterActivity : WatchActivity(), AmbientLifecycleObserver.AmbientLifecycleCallback {
    private lateinit var page: CounterPage
    private lateinit var store: LapStore
    private lateinit var rite: Rite
    private var laps = Laps()

    private val askToNotify =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) {
            OngoingLaps.update(this, rite, laps)
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        setTheme(R.style.WatchTheme)
        super.onCreate(savedInstanceState)
        store = LapStore(this)
        page = CounterPage(this, onLap = ::countLap, onUndo = ::undo, onNext = ::next)
        setContentView(page)
        lifecycle.addObserver(AmbientLifecycleObserver(this, this))
        open(riteFrom(intent))
        // Before the first lap, so that no question comes up while walking.
        if (laps.done == 0 && Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            askToNotify.launch(Manifest.permission.POST_NOTIFICATIONS)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        open(riteFrom(intent))
    }

    override fun onEnterAmbient(ambientDetails: AmbientLifecycleObserver.AmbientDetails) {
        page.ambient = true
    }

    override fun onUpdateAmbient() = page.redraw()

    override fun onExitAmbient() {
        page.ambient = false
    }

    private fun riteFrom(intent: Intent): Rite =
        Rite.entries.find { it.name == intent.getStringExtra(EXTRA_RITE) } ?: Rite.TAWAF

    private fun open(rite: Rite) {
        this.rite = rite
        change(store.load(rite))
    }

    private fun countLap() {
        // The touch that wakes the screen is not a lap.
        if (page.ambient) return
        val counted = laps.plusOne(System.currentTimeMillis())
        if (counted == laps) return
        change(counted)
        buzz(if (counted.isComplete) longArrayOf(0, 180, 120, 180, 120, 400) else longArrayOf(0, 90))
    }

    private fun undo() {
        change(laps.minusOne())
        buzz(longArrayOf(0, 40, 80, 40))
    }

    private fun next() {
        if (rite == Rite.TAWAF) {
            if (store.load(Rite.SAI).isComplete) store.save(Rite.SAI, Laps())
            // The system may bring this screen back later: it must come back as Sa'i.
            setIntent(Intent(intent).putExtra(EXTRA_RITE, Rite.SAI.name))
            open(Rite.SAI)
        } else {
            change(Laps())
        }
    }

    private fun change(laps: Laps) {
        this.laps = laps
        store.save(rite, laps)
        page.show(rite, laps)
        OngoingLaps.update(this, rite, laps)
    }

    private fun buzz(pattern: LongArray) {
        getSystemService(Vibrator::class.java)
            ?.vibrate(VibrationEffect.createWaveform(pattern, -1))
    }

    companion object {
        const val EXTRA_RITE = "rite"
    }
}
