package com.umrahduas.umrah_duas.watch

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LapsTest {
    private val start = 1_800_000_000_000L
    private val lap = 6 * 60_000L

    private fun counted(n: Int) = (1..n).fold(Laps()) { laps, i -> laps.plusOne(start + i * lap) }

    @Test
    fun `seven laps complete the rite and an eighth is not counted`() {
        assertTrue(counted(6).inProgress)
        assertTrue(counted(7).isComplete)
        assertEquals(counted(7), counted(8))
    }

    @Test
    fun `a double tap is one lap`() {
        val one = Laps().plusOne(start)
        assertEquals(1, one.plusOne(start + 400).done)
        assertEquals(2, one.plusOne(start + Laps.SAME_TAP_MS).done)
    }

    @Test
    fun `undo stops at zero and the lap can be counted again at once`() {
        assertEquals(0, Laps().minusOne().done)
        val three = counted(3)
        val back = three.minusOne()
        assertEquals(2, back.done)
        assertEquals(3, back.plusOne(three.changedAtMs + 100).done)
        assertEquals(1, Laps().plusOne(start).minusOne().plusOne(start + 100).done)
    }

    @Test
    fun `undo does not make the count look old`() {
        val back = counted(3).minusOne()
        assertEquals(back, back.freshAt(start + 3 * lap + 60_000L))
    }

    @Test
    fun `yesterday's count is forgotten`() {
        val three = counted(3)
        assertEquals(three, three.freshAt(three.changedAtMs + 60 * 60_000L))
        assertEquals(0, three.freshAt(three.changedAtMs + Laps.KEEP_MS).done)
        // The clock was set back.
        assertEquals(0, three.freshAt(three.changedAtMs - 1).done)
    }

    @Test
    fun `the suggested rite is the one under way, else the next one`() {
        val none = Laps()
        assertEquals(Rite.TAWAF, Laps.suggested(none, none))
        assertEquals(Rite.TAWAF, Laps.suggested(counted(3), none))
        assertEquals(Rite.SAI, Laps.suggested(counted(7), none))
        val sai = Laps(2, start + 20 * lap)
        assertEquals(Rite.SAI, Laps.suggested(counted(7), sai))
        assertEquals(Rite.TAWAF, Laps.suggested(counted(7), Laps(7, start + 20 * lap)))
        // A second Tawaf after an Umrah.
        assertEquals(Rite.TAWAF, Laps.suggested(Laps(1, start + 30 * lap), Laps(7, start + 20 * lap)))
        assertFalse(none.inProgress)
    }
}
