package com.rawat.rawat.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class RawatWidgetStoreTest {
    @Test
    fun parseSnapshotJson_parsesTasksAndDueCount() {
        val raw = """
            {
              "dueTodayCount": 2,
              "dueTodayLabel": "Perlu Dirawat Hari Ini",
              "emptyTitle": "Semua Terjadwal Aman",
              "tasks": [
                {"id": "t1", "name": "Ganti Oli", "statusLabel": "Terlambat!", "isCritical": true},
                {"id": "", "name": "Invalid", "statusLabel": "-", "isCritical": false},
                {"id": "t2", "name": "Cuci AC", "statusLabel": "2 hari lagi", "isCritical": false}
              ]
            }
        """.trimIndent()

        val board = RawatWidgetStore.parseSnapshotJson(
            raw = raw,
            fallbackDueTodayLabel = "Due Today",
            fallbackEmptyTitle = "All Clear",
        )

        assertEquals(2, board.dueTodayCount)
        assertEquals("Perlu Dirawat Hari Ini", board.dueTodayLabel)
        assertEquals(2, board.tasks.size)
        assertEquals("t1", board.tasks[0].id)
        assertTrue(board.tasks[0].isCritical)
        assertEquals("t2", board.tasks[1].id)
    }

    @Test
    fun parseSnapshotJson_returnsSafeFallbackOnMalformedJson() {
        val board = RawatWidgetStore.parseSnapshotJson(
            raw = "{corrupt",
            fallbackDueTodayLabel = "Due Today",
            fallbackEmptyTitle = "All Clear",
        )

        assertEquals(0, board.dueTodayCount)
        assertEquals("Due Today", board.dueTodayLabel)
        assertEquals("All Clear", board.emptyTitle)
        assertTrue(board.tasks.isEmpty())
    }

    @Test
    fun removeTaskFromSnapshotJson_removesCompletedTaskAndDecrementsCount() {
        val raw = """
            {
              "dueTodayCount": 2,
              "dueTodayLabel": "Due Today",
              "emptyTitle": "All Clear",
              "tasks": [
                {"id": "t1", "name": "Ganti Oli", "statusLabel": "Terlambat!", "isCritical": true},
                {"id": "t2", "name": "Cuci AC", "statusLabel": "1 hari lagi", "isCritical": false}
              ]
            }
        """.trimIndent()

        val updated = RawatWidgetStore.removeTaskFromSnapshotJson(raw, "t1")
        assertNotNull(updated)

        val parsed = RawatWidgetStore.parseSnapshotJson(
            raw = updated!!,
            fallbackDueTodayLabel = "Due Today",
            fallbackEmptyTitle = "All Clear",
        )
        assertEquals(1, parsed.dueTodayCount)
        assertEquals(1, parsed.tasks.size)
        assertEquals("t2", parsed.tasks.single().id)
    }

    @Test
    fun parseStringArray_ignoresBlankEntriesAndMalformedPayloads() {
        assertEquals(
            listOf("item_1", "item_2"),
            RawatWidgetStore.parseStringArray("""["item_1", "", "item_2"]"""),
        )
        assertTrue(RawatWidgetStore.parseStringArray("not-json").isEmpty())
        assertNull(RawatWidgetStore.removeTaskFromSnapshotJson("not-json", "t1"))
    }
}
