package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.Track
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class EnrichedPickTests {

    private fun track(title: String) = Track(id = "id-$title", title = title, artist = "Artist", mbid = null, imageUrl = null)
    private fun enriched(track: Track) = track.copy(imageUrl = "img-${track.title}")

    @Test
    fun `보강된 곡만 순서대로 limit곡까지 고른다`() {
        val candidates = (1..5).map { track("T$it") }
        val results = candidates.mapIndexed { i, t -> if (i == 1) t else enriched(t) } // T2만 못 찾음

        val picked = EnrichedPick.pick(candidates, results, limit = 3)

        assertEquals(listOf("T1", "T3", "T4"), picked.tracks.map { it.title })
        assertFalse(picked.degraded)
    }

    @Test
    fun `보강된 곡이 limit보다 적으면 있는 만큼만 고른다`() {
        val candidates = (1..3).map { track("T$it") }
        val results = listOf(enriched(candidates[0]), candidates[1], candidates[2])

        assertEquals(listOf("T1"), EnrichedPick.pick(candidates, results, limit = 20).tracks.map { it.title })
    }

    @Test
    fun `한 곡도 보강되지 않으면 원본 앞 limit곡을 고르고 degraded다`() {
        val candidates = (1..30).map { track("T$it") }

        val picked = EnrichedPick.pick(candidates, candidates, limit = 20)

        assertEquals(candidates.take(20), picked.tracks)
        assertTrue(picked.degraded)
    }
}
