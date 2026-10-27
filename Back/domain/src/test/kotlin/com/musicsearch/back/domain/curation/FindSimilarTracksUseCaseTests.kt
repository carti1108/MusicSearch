package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.InvalidSeedException
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLinks
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import java.time.Duration
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class FindSimilarTracksUseCaseTests {

    private val recommender = FakeRecommender(listOf(track("A"), track("B")))
    private val enricher = FakeEnricher()
    private val cache = InMemoryCache()

    private fun useCase() = FindSimilarTracksUseCase(recommender, TrackEnrichment(listOf(enricher)), cache)

    @Test
    fun `캐시에 없으면 20곡을 추천받아 보강하고 앱과 정규화 키로 30분 저장한다`() {
        val result = useCase().execute("Get Lucky", "Daft Punk")

        assertEquals(listOf(Triple("Get Lucky", "Daft Punk", 20)), recommender.calls)
        val expected = listOf(track("A"), track("B")).map {
            it.copy(thumbnailUrl = "thumb", link = TrackLinks.search(MusicApp.SPOTIFY, it.title, it.artist))
        }
        assertEquals(SimilarTracks("Get Lucky", "Daft Punk", expected), result)
        val saved = cache.saved.single()
        assertEquals("get lucky|daft punk" to MusicApp.SPOTIFY, saved.first)
        assertEquals(Duration.ofMinutes(30), saved.second)
    }

    @Test
    fun `앱이 다르면 캐시를 따로 쓴다`() {
        useCase().execute("Get Lucky", "Daft Punk", MusicApp.SPOTIFY)
        useCase().execute("Get Lucky", "Daft Punk", MusicApp.APPLE_MUSIC)

        assertEquals(2, recommender.calls.size)
    }

    @Test
    fun `표기만 다른 같은 시드는 같은 캐시를 탄다`() {
        useCase().execute("Get Lucky (feat. Pharrell Williams)", "Daft Punk")
        useCase().execute("get lucky", "DAFT PUNK")

        assertEquals(1, recommender.calls.size)
    }

    @Test
    fun `캐시 히트여도 시드는 이번 요청의 표기로 돌려준다`() {
        useCase().execute("Get Lucky (feat. X)", "Daft Punk")

        val result = useCase().execute("get lucky", "DAFT PUNK")

        assertEquals("get lucky", result.seedTitle)
        assertEquals("DAFT PUNK", result.seedArtist)
    }

    @Test
    fun `보강이 한 곡도 안 되면 5분 저장한다`() {
        enricher.enabled = false

        useCase().execute("Get Lucky", "Daft Punk")

        assertEquals(Duration.ofMinutes(5), cache.saved.single().second)
    }

    @Test
    fun `추천이 실패하면 저장하지 않고 예외를 그대로 던진다`() {
        recommender.failure = SourceUnavailableException(SourceKind.TRACKS, "catalog-similar", "시드 장르 없음")

        assertFailsWith<SourceUnavailableException> { useCase().execute("Get Lucky", "Daft Punk") }
        assertTrue(cache.saved.isEmpty())
    }

    @Test
    fun `시드가 공백이면 캐시도 추천도 거치지 않는다`() {
        assertFailsWith<InvalidSeedException> { useCase().execute(" ", "Daft Punk") }
        assertFailsWith<InvalidSeedException> { useCase().execute("a".repeat(201), "Daft Punk") }
        assertEquals(0, cache.getCalls)
        assertTrue(recommender.calls.isEmpty())
    }

    // --- 가짜 객체 ---

    private fun track(title: String) = Track(id = "id-$title", title = title, artist = "Artist", mbid = null, imageUrl = null)

    private class FakeRecommender(private val tracks: List<Track>) : SimilarTrackRecommender {
        val calls = mutableListOf<Triple<String, String, Int>>()
        var failure: RuntimeException? = null

        override fun recommend(title: String, artist: String, limit: Int): List<Track> {
            calls += Triple(title, artist, limit)
            failure?.let { throw it }
            return tracks
        }
    }

    private class FakeEnricher(var enabled: Boolean = true) : TrackMetadataEnricher {
        override val app = MusicApp.SPOTIFY

        override fun enrich(tracks: List<Track>): List<Track> =
            if (enabled) tracks.map { it.copy(thumbnailUrl = "thumb") } else tracks
    }

    private class InMemoryCache : SimilarTracksCache {
        private val store = mutableMapOf<Pair<String, MusicApp>, SimilarTracks>()
        val saved = mutableListOf<Pair<Pair<String, MusicApp>, Duration>>()
        var getCalls = 0

        override fun get(seedKey: String, app: MusicApp): SimilarTracks? {
            getCalls++
            return store[seedKey to app]
        }

        override fun put(seedKey: String, app: MusicApp, result: SimilarTracks, ttl: Duration) {
            saved += (seedKey to app) to ttl
            store[seedKey to app] = result
        }
    }
}
