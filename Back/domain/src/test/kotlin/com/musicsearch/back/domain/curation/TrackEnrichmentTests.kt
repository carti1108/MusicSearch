package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.track.TrackLinks
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class TrackEnrichmentTests {

    private val tracks = listOf(track("T1"), track("T2"), track("T3"))

    @Test
    fun `못 찾은 곡도 같은 순서로 남고 링크가 없는 곡에만 검색 링크가 붙는다`() {
        val enrichment = TrackEnrichment(listOf(FakeEnricher { it.title == "T2" }))

        val result = enrichment.enrich(tracks, MusicApp.SPOTIFY)

        assertEquals(listOf("T1", "T2", "T3"), result.tracks.map { it.title })
        assertEquals(listOf(null, "img-T2", null), result.tracks.map { it.imageUrl })
        assertEquals(listOf(TrackLink.Kind.SEARCH, TrackLink.Kind.TRACK, TrackLink.Kind.SEARCH), result.tracks.map { it.link?.kind })
        assertFalse(result.degraded)
    }

    @Test
    fun `어댑터가 있는데 한 곡도 보강되지 않으면 degraded다`() {
        val result = TrackEnrichment(listOf(FakeEnricher { false })).enrich(tracks, MusicApp.SPOTIFY)

        assertEquals(3, result.tracks.size)
        assertTrue(result.degraded)
    }

    @Test
    fun `어댑터가 없는 앱은 degraded가 아니고 그 앱의 검색 링크가 붙는다`() {
        val result = TrackEnrichment(listOf(FakeEnricher { true })).enrich(tracks, MusicApp.APPLE_MUSIC)

        assertEquals(tracks.map { TrackLinks.search(MusicApp.APPLE_MUSIC, it.title, it.artist) }, result.tracks.map { it.link })
        assertFalse(result.degraded)
    }

    @Test
    fun `다른 앱의 링크는 고른 앱의 검색 링크로 바꾼다`() {
        val spotifyLinked = track("T1").copy(link = TrackLink(MusicApp.SPOTIFY, "https://s/T1", TrackLink.Kind.TRACK))

        val result = TrackEnrichment(emptyList()).enrich(listOf(spotifyLinked), MusicApp.APPLE_MUSIC)

        assertEquals(TrackLinks.search(MusicApp.APPLE_MUSIC, "T1", "Artist"), result.tracks.single().link)
    }

    @Test
    fun `빈 목록은 degraded가 아니다`() {
        assertFalse(TrackEnrichment(listOf(FakeEnricher { true })).enrich(emptyList(), MusicApp.SPOTIFY).degraded)
    }

    @Test
    fun `어댑터가 개수를 바꿔 돌려주면 원본을 쓴다`() {
        val broken = object : TrackMetadataEnricher {
            override val app = MusicApp.SPOTIFY
            override fun enrich(tracks: List<Track>): List<Track> = tracks.take(1)
        }

        val result = TrackEnrichment(listOf(broken)).enrich(tracks, MusicApp.SPOTIFY)

        assertEquals(listOf("T1", "T2", "T3"), result.tracks.map { it.title })
    }

    @Test
    fun `같은 앱의 어댑터가 둘이면 실패한다`() {
        assertFailsWith<IllegalArgumentException> { TrackEnrichment(listOf(FakeEnricher { true }, FakeEnricher { true })) }
    }

    private fun track(title: String) = Track(id = "id-$title", title = title, artist = "Artist", mbid = null, imageUrl = null)

    private class FakeEnricher(private val finds: (Track) -> Boolean) : TrackMetadataEnricher {
        override val app = MusicApp.SPOTIFY

        override fun enrich(tracks: List<Track>): List<Track> = tracks.map {
            if (finds(it)) it.copy(imageUrl = "img-${it.title}", link = TrackLink(app, "https://s/${it.title}", TrackLink.Kind.TRACK)) else it
        }
    }
}
