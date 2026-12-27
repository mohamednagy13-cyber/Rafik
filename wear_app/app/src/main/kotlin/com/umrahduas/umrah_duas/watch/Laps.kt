package com.umrahduas.umrah_duas.watch

import android.content.Context

enum class Rite { TAWAF, SAI }

/** Laps finished so far in one rite. Every change returns a new value. */
data class Laps(val done: Int = 0, val changedAtMs: Long = 0L) {
    val isComplete get() = done >= TOTAL
    val inProgress get() = done in 1 until TOTAL

    /** A second tap straight after the first is the same lap, not another one. */
    fun plusOne(nowMs: Long): Laps =
        if (isComplete || (done > 0 && nowMs - changedAtMs in 0 until SAME_TAP_MS)) this
        else Laps(done + 1, nowMs)

    /** Leaves the time alone, so that the right lap can be counted at once. */
    fun minusOne(): Laps = Laps((done - 1).coerceAtLeast(0), 0L.takeIf { done <= 1 } ?: (changedAtMs - SAME_TAP_MS))

    /** Yesterday's count must not be taken for today's. */
    fun freshAt(nowMs: Long): Laps = if (nowMs - changedAtMs in 0 until KEEP_MS) this else Laps()

    companion object {
        const val TOTAL = 7
        const val SAME_TAP_MS = 1_500L
        const val KEEP_MS = 12 * 60 * 60_000L

        /** The rite the pilgrim most likely wants: the one under way, else the next. */
        fun suggested(tawaf: Laps, sai: Laps): Rite = when {
            sai.inProgress && sai.changedAtMs >= tawaf.changedAtMs -> Rite.SAI
            tawaf.inProgress -> Rite.TAWAF
            tawaf.isComplete && !(sai.isComplete && sai.changedAtMs >= tawaf.changedAtMs) -> Rite.SAI
            else -> Rite.TAWAF
        }
    }
}

/** Keeps the counts when the watch app is closed or the watch restarts. */
class LapStore(context: Context) {
    private val prefs = context.getSharedPreferences("rafik_watch_laps", Context.MODE_PRIVATE)

    fun load(rite: Rite, nowMs: Long = System.currentTimeMillis()): Laps =
        Laps(prefs.getInt("${rite.name}_done", 0), prefs.getLong("${rite.name}_at", 0L))
            .freshAt(nowMs)

    fun save(rite: Rite, laps: Laps) {
        prefs.edit()
            .putInt("${rite.name}_done", laps.done)
            .putLong("${rite.name}_at", laps.changedAtMs)
            .apply()
    }
}
