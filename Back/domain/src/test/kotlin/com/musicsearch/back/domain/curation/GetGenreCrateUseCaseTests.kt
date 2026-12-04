package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.FakeGenreTaxonomy
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreNode
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.TrackSelector
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import java.time.Duration
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class GetGenreCrateUseCaseTests {

    private val settings = RecommendationSettings(randomize = false)
    private val vectorizer = TrackVectorizer(FakeGenreTaxonomy(), settings)
    private val graph = GenreGraph(
        listOf(GenreNode("french-house", "French House", "electronic"), GenreNode("jazz", "Jazz", "jazz")),
    )
    private val enricher = FakeEnricher()
    private val cache = InMemoryCache()

    private fun useCase(tracks: List<CatalogTrack>) = GetGenreCrateUseCase(
        genres = graph,
        snapshots = CatalogSnapshotHolder(CatalogSnapshot(tracks, vectorizer)),
        selector = TrackSelector(settings, Random(0)),
        settings = settings,
        enrichment = TrackEnrichment(listOf(enricher)),
        cache = cache,
    )

    private fun song(
        title: String,
        artist: String,
        genres: Set<String> = setOf("French House"),
        popularity: Double = 0.0,
        albumId: String? = null,
        albumTitle: String? = albumId?.let { "Album $it" },
    ) = CatalogTrack(
        id = "key:$title|$artist", title = title, artist = artist, isrc = null, mbid = null, releaseDate = null,
        genres = genres, popularity = popularity, albumId = albumId, albumTitle = albumTitle,
    )

    @Test
    fun `장르 id가 같은 곡만 인기도 감쇄 순으로 아티스트당 2곡까지 담는다`() {
        val tracks = listOf(
            song("A1", "A", popularity = 0.0),
            song("A2", "A", popularity = 0.1),
            song("A3", "A", popularity = 0.2),
            song("B1", "B", popularity = 1.0),
            song("J1", "J", genres = setOf("jazz")),
        )

        val crate = useCase(tracks).execute("french-house")

        assertEquals(listOf("A1", "A2", "B1"), crate.tracks.map { it.title })
        assertEquals("French House", crate.genreName)
    }

    @Test
    fun `곡은 최대 20곡이다`() {
        val tracks = (1..30).map { song("T$it", "Artist $it") }

        assertEquals(20, useCase(tracks).execute("french-house").tracks.size)
    }

    @Test
    fun `앨범은 크레이트 순서대로 겹치지 않게 최대 10건이고 앨범 없는 곡은 건너뛴다`() {
        val tracks = listOf(
            song("A1", "A", popularity = 0.0, albumId = "1"),
            song("A2", "A", popularity = 0.1, albumId = "1"),
            song("B1", "B", popularity = 0.2),
            song("C1", "C", popularity = 0.3, albumId = "2"),
        ) + (1..12).map { song("X$it", "X$it", popularity = 0.5, albumId = "x$it") }

        val albums = useCase(tracks).execute("french-house").albums

        assertEquals(10, albums.size)
        assertEquals(listOf("1", "2"), albums.take(2).map { it.id })
        assertEquals(CrateAlbum("1", "Album 1", "A", imageUrl = "img-A1"), albums.first())
    }

    @Test
    fun `20곡 밖 앨범의 대표곡도 보강해 이미지를 붙인다`() {
        // 앞 20곡은 앨범이 없고 21번째 곡만 앨범이 있다
        val tracks = (1..21).map { song("T$it", "Artist $it", popularity = it / 100.0, albumId = "21".takeIf { _ -> it == 21 }) }

        val crate = useCase(tracks).execute("french-house")

        assertEquals(20, crate.tracks.size)
        assertEquals(listOf(CrateAlbum("21", "Album 21", "Artist 21", imageUrl = "img-T21")), crate.albums)
    }

    @Test
    fun `장르 사전에 없는 id면 GenreNotFoundException이다`() {
        assertFailsWith<GenreNotFoundException> { useCase(listOf(song("A1", "A"))).execute("vaporwave") }
    }

    @Test
    fun `장르 id가 공백이거나 100자를 넘으면 InvalidGenreIdException이고 캐시를 거치지 않는다`() {
        assertFailsWith<InvalidGenreIdException> { useCase(emptyList()).execute("  ") }
        assertFailsWith<InvalidGenreIdException> { useCase(emptyList()).execute("a".repeat(101)) }
        assertEquals(0, cache.getCalls)
    }

    @Test
    fun `그 장르 곡이 0곡이면 TRACKS 소스 실패이고 캐시하지 않는다`() {
        val e = assertFailsWith<SourceUnavailableException> {
            useCase(listOf(song("J1", "J", genres = setOf("jazz")))).execute("french-house")
        }
        assertEquals(SourceKind.TRACKS, e.kind)
        assertTrue(cache.saved.isEmpty())
    }

    @Test
    fun `결과를 장르와 앱으로 30분 캐시하고 다음 요청은 캐시에서 준다`() {
        val first = useCase(listOf(song("A1", "A"))).execute("french-house")

        val second = useCase(emptyList()).execute("french-house")

        assertEquals(listOf(("french-house" to MusicApp.SPOTIFY) to CurationTtl.DEFAULT), cache.saved)
        assertEquals(first, second)
    }

    private class FakeEnricher : TrackMetadataEnricher {
        override val app = MusicApp.SPOTIFY

        override fun enrich(tracks: List<Track>): List<Track> = tracks.map { it.copy(imageUrl = "img-${it.title}") }
    }

    private class InMemoryCache : GenreCrateCache {
        private val store = mutableMapOf<Pair<String, MusicApp>, GenreCrate>()
        val saved = mutableListOf<Pair<Pair<String, MusicApp>, Duration>>()
        var getCalls = 0

        override fun get(genreId: String, app: MusicApp): GenreCrate? {
            getCalls++
            return store[genreId to app]
        }

        override fun put(genreId: String, app: MusicApp, crate: GenreCrate, ttl: Duration) {
            saved += (genreId to app) to ttl
            store[genreId to app] = crate
        }
    }
}
