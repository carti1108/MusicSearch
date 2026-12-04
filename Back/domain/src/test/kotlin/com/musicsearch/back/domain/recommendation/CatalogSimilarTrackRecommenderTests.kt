package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.catalog.GenreOverride
import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertSame

class CatalogSimilarTrackRecommenderTests {

    private val settings = RecommendationSettings(randomize = false)
    private val vectorizer = TrackVectorizer(
        FakeGenreTaxonomy(mapOf("french house" to "electronic", "house" to "electronic", "jazz" to "jazz")),
        settings,
    )

    private class FakeGenreSource(
        private val recording: Set<String> = emptySet(),
        private val failure: SourceUnavailableException? = null,
    ) : GenreSource {
        var recordingCalls = 0
        override fun recordingGenres(isrc: String?, title: String, artist: String): Set<String> {
            recordingCalls++
            failure?.let { throw it }
            return recording
        }
    }

    private class FakeOverrides(private val table: Map<String, Set<String>> = emptyMap()) : GenreOverrides {
        override fun genresOf(title: String, artist: String): Set<String> = table[TrackKey.of(title, artist)].orEmpty()
        override fun all(): List<GenreOverride> = emptyList()
    }

    private val catalog = listOf(
        track("Get Lucky", artist = "Daft Punk", genres = setOf("french house")),
        track("Around the World", artist = "Daft Punk", genres = setOf("house")),
        track("Music Sounds Better", artist = "Stardust", genres = setOf("french house")),
        track("So What", artist = "Miles Davis", genres = setOf("jazz")),
    )

    private fun recommender(
        tracks: List<CatalogTrack> = catalog,
        genreSource: GenreSource = FakeGenreSource(),
        overrides: GenreOverrides = FakeOverrides(),
        artists: ArtistProfileRegistry = ArtistProfileRegistry(emptyList()),
    ) = CatalogSimilarTrackRecommender(
        snapshots = CatalogSnapshotHolder(CatalogSnapshot(tracks, vectorizer)),
        vectorizer = vectorizer,
        genreSource = genreSource,
        overrides = overrides,
        genreSimilarity = CosineGenreSimilarity,
        scoring = NoveltyDecayScoring(settings.lambda),
        selector = TrackSelector(settings, Random(0)),
        settings = settings,
        artists = artists,
    )

    @Test
    fun `카탈로그에 시드가 있으면 그 곡의 장르로 찾고 시드 자신은 뺀다`() {
        val source = FakeGenreSource()
        val titles = recommender(genreSource = source).recommend("Get Lucky (feat. Pharrell Williams)", "Daft Punk", 20).map { it.title }
        assertEquals(listOf("Music Sounds Better", "Around the World"), titles)
        assertEquals(0, source.recordingCalls)
    }

    @Test
    fun `시드와 정규화 키가 같은 곡은 id가 달라도 모두 뺀다`() {
        val tracks = catalog + track("Get Lucky - Radio Edit", artist = "Daft Punk", genres = setOf("french house"), id = "isrc:OTHER")
        val titles = recommender(tracks).recommend("Get Lucky", "Daft Punk", 20).map { it.title }
        assertEquals(listOf("Music Sounds Better", "Around the World"), titles)
    }

    @Test
    fun `카탈로그에 없으면 직접 지정 장르를 쓰고 외부 조회는 하지 않는다`() {
        val source = FakeGenreSource(recording = setOf("house"))
        val overrides = FakeOverrides(mapOf(TrackKey.of("Blue in Green", "Bill Evans") to setOf("jazz")))
        val titles = recommender(genreSource = source, overrides = overrides).recommend("Blue in Green", "Bill Evans", 20).map { it.title }
        assertEquals(listOf("So What"), titles)
        assertEquals(0, source.recordingCalls)
    }

    @Test
    fun `직접 지정도 없으면 외부 소스의 곡 장르를 쓰고 같은 아티스트 곡의 장르는 쓰지 않는다`() {
        val source = FakeGenreSource(recording = setOf("Jazz"))
        // Daft Punk의 카탈로그 곡은 house 계열이지만, 시드 곡 자체의 장르(jazz)로 찾는다
        val titles = recommender(genreSource = source).recommend("Unknown Jazz Cover", "Daft Punk", 20).map { it.title }
        assertEquals(listOf("So What"), titles)
        assertEquals(1, source.recordingCalls)
    }

    @Test
    fun `어디에도 장르가 없으면 TRACKS 소스 실패다`() {
        val e = assertFailsWith<SourceUnavailableException> { recommender().recommend("Unknown", "Nobody", 20) }
        assertEquals(SourceKind.TRACKS, e.kind)
    }

    @Test
    fun `시드 장르가 전부 미분류라 모든 유사도가 0이면 TRACKS 소스 실패다`() {
        val source = FakeGenreSource(recording = setOf("vaporwave"))
        val e = assertFailsWith<SourceUnavailableException> {
            recommender(genreSource = source).recommend("Lisa Frank 420", "Macintosh Plus", 20)
        }
        assertEquals(SourceKind.TRACKS, e.kind)
    }

    @Test
    fun `곡명이나 아티스트가 공백이면 InvalidSeedException이다`() {
        assertFailsWith<InvalidSeedException> { recommender().recommend("  ", "Daft Punk", 20) }
        assertFailsWith<InvalidSeedException> { recommender().recommend("Get Lucky", "", 20) }
    }

    @Test
    fun `GenreSource가 실패하면 그 예외가 그대로 나간다`() {
        val failure = SourceUnavailableException(SourceKind.TRACKS, "itunes-genre", "HTTP 503")
        val e = assertFailsWith<SourceUnavailableException> {
            recommender(genreSource = FakeGenreSource(failure = failure)).recommend("Blue in Green", "Bill Evans", 20)
        }
        assertSame(failure, e)
    }

    @Test
    fun `카탈로그가 비어 있으면 GenreSource를 부르기 전에 TRACKS 소스 실패다`() {
        val source = FakeGenreSource(recording = setOf("jazz"))
        val e = assertFailsWith<SourceUnavailableException> {
            recommender(tracks = emptyList(), genreSource = source).recommend("Blue in Green", "Bill Evans", 20)
        }
        assertEquals(SourceKind.TRACKS, e.kind)
        assertEquals(0, source.recordingCalls)
    }

    // --- 가수 사전 (REC-001-E, REC-001-F) ---

    @Test
    fun `카탈로그 밖 시드의 가수가 사전에 있으면 외부 조회 없이 사전 장르로 찾는다`() {
        val source = FakeGenreSource(recording = setOf("jazz"))
        val artists = ArtistProfileRegistry(listOf(ArtistProfile("Justice", genres = setOf("french house"))))

        val result = recommender(genreSource = source, artists = artists).recommend("D.A.N.C.E.", "Justice", 2)

        assertEquals(0, source.recordingCalls)
        // 사전 장르(french house)로 찾았으므로 jazz 곡이 아니라 french house 곡이 나온다
        assertEquals(setOf("Get Lucky", "Music Sounds Better"), result.map { it.title }.toSet())
    }

    @Test
    fun `장르가 같으면 시드 가수와 연결된 가수의 곡이 먼저 나온다`() {
        val tracks = listOf(
            track("A", artist = "Stranger", genres = setOf("jazz")),
            track("B", artist = "Friend", genres = setOf("jazz")),
            track("Seed", artist = "Bill Evans", genres = setOf("jazz")),
        )
        val artists = ArtistProfileRegistry(
            listOf(ArtistProfile("Bill Evans", related = setOf("Friend")), ArtistProfile("Friend"), ArtistProfile("Stranger")),
        )

        val result = recommender(tracks, artists = artists).recommend("Seed", "Bill Evans", 2)

        assertEquals(listOf("B", "A"), result.map { it.title })
    }

    @Test
    fun `유사도는 장르 코사인 0점75와 가수 연결망 0점25의 합이다`() {
        val tracks = listOf(
            track("Same Category", artist = "Friend", genres = setOf("house")), // 장르 코사인 0.2, 직접 연결 1.0
            track("Other", artist = "Stranger", genres = setOf("jazz")), // 둘 다 0
            track("Same Genre", artist = "Stranger", genres = setOf("french house")), // 장르 코사인 1.0, 연결 없음
        )
        val artists = ArtistProfileRegistry(
            listOf(ArtistProfile("Justice", genres = setOf("french house"), related = setOf("Friend")), ArtistProfile("Friend"), ArtistProfile("Stranger")),
        )
        val similarities = mutableListOf<Double>()
        val spy = ScoringPolicy { similarity, _ -> similarities += similarity; similarity }

        CatalogSimilarTrackRecommender(
            snapshots = CatalogSnapshotHolder(CatalogSnapshot(tracks, vectorizer)),
            vectorizer = vectorizer,
            genreSource = FakeGenreSource(),
            overrides = FakeOverrides(),
            genreSimilarity = CosineGenreSimilarity,
            scoring = spy,
            selector = TrackSelector(settings, Random(0)),
            settings = settings,
            artists = artists,
        ).recommend("D.A.N.C.E.", "Justice", 3)

        assertEquals(3, similarities.size)
        assertEquals(0.75 * 0.2 + 0.25 * 1.0, similarities[0], 1e-9)
        assertEquals(0.0, similarities[1], 1e-9)
        assertEquals(0.75, similarities[2], 1e-9)
    }
}
