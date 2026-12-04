package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.catalog.GenreOverride
import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class SuggestTrackGenresUseCaseTests {

    private val vectorizer = TrackVectorizer(FakeGenreTaxonomy(), RecommendationSettings())
    private val graph = GenreGraph(
        listOf(
            GenreNode("french-house", "French House", "electronic"),
            GenreNode("house", "House", "electronic"),
            GenreNode("jazz", "Jazz", "jazz"),
        ),
    )

    private class FakeGenreSource(
        private val genres: Set<String> = emptySet(),
        private val failure: SourceUnavailableException? = null,
    ) : GenreSource {
        var calls = 0
        override fun recordingGenres(isrc: String?, title: String, artist: String): Set<String> {
            calls++
            failure?.let { throw it }
            return genres
        }
    }

    private class FakeOverrides(private val table: Map<String, Set<String>> = emptyMap()) : GenreOverrides {
        override fun genresOf(title: String, artist: String): Set<String> = table[TrackKey.of(title, artist)].orEmpty()
        override fun all(): List<GenreOverride> = emptyList()
    }

    private fun useCase(
        tracks: List<CatalogTrack> = emptyList(),
        overrides: GenreOverrides = FakeOverrides(),
        artists: ArtistProfileRegistry = ArtistProfileRegistry(emptyList()),
        genreSource: GenreSource = FakeGenreSource(),
    ) = SuggestTrackGenresUseCase(
        genres = graph,
        snapshots = CatalogSnapshotHolder(CatalogSnapshot(tracks, vectorizer)),
        overrides = overrides,
        artists = artists,
        genreSource = genreSource,
    )

    private fun ids(result: List<GenreNode>) = result.map { it.id }

    @Test
    fun `카탈로그에 같은 곡이 있으면 그 곡의 사전 세부장르를 id 순으로 제안하고 외부 조회는 하지 않는다`() {
        val source = FakeGenreSource(setOf("jazz"))
        val tracks = listOf(track("Get Lucky", "Daft Punk", genres = setOf("house", "French House", "dance")))

        val result = useCase(tracks, genreSource = source).execute("Get Lucky (feat. Pharrell Williams)", "Daft Punk")

        assertEquals(listOf("french-house", "house"), ids(result))
        assertEquals(GenreNode("french-house", "French House", "electronic"), result.first())
        assertEquals(0, source.calls)
    }

    @Test
    fun `같은 곡이 없으면 앨범 제목과 가수가 같은 카탈로그 곡들의 장르를 합친다`() {
        val tracks = listOf(
            track("Get Lucky", "Daft Punk", genres = setOf("french house")).copy(albumId = "1", albumTitle = "Random Access Memories"),
            track("Contact", "Daft Punk", genres = setOf("house")).copy(albumId = "1", albumTitle = "Random Access Memories"),
            track("Other", "Someone", genres = setOf("jazz")).copy(albumId = "2", albumTitle = "Random Access Memories"),
        )

        assertEquals(listOf("french-house", "house"), ids(useCase(tracks).execute("Random Access Memories", "Daft Punk")))
    }

    @Test
    fun `카탈로그에 없으면 직접 지정 표, 그다음 가수 사전 순이다`() {
        val overrides = FakeOverrides(mapOf(TrackKey.of("So What", "Miles Davis") to setOf("jazz")))
        val artists = ArtistProfileRegistry(listOf(ArtistProfile("Miles Davis", genres = setOf("house"))))

        assertEquals(listOf("jazz"), ids(useCase(overrides = overrides, artists = artists).execute("So What", "Miles Davis")))
        assertEquals(listOf("house"), ids(useCase(artists = artists).execute("Blue in Green", "Miles Davis")))
    }

    @Test
    fun `앞 단계 장르가 전부 사전 밖이면 다음 단계로 넘어간다`() {
        val tracks = listOf(track("Get Lucky", "Daft Punk", genres = setOf("dance")))
        val artists = ArtistProfileRegistry(listOf(ArtistProfile("Daft Punk", genres = setOf("french house"))))

        assertEquals(listOf("french-house"), ids(useCase(tracks, artists = artists).execute("Get Lucky", "Daft Punk")))
    }

    @Test
    fun `앞 단계가 모두 비면 iTunes 장르를 쓴다`() {
        val source = FakeGenreSource(setOf("Jazz"))

        assertEquals(listOf("jazz"), ids(useCase(genreSource = source).execute("Unknown", "Nobody")))
        assertEquals(1, source.calls)
    }

    @Test
    fun `iTunes 조회가 실패하거나 어디에도 없으면 빈 목록이다`() {
        val failing = FakeGenreSource(failure = SourceUnavailableException(SourceKind.TRACKS, "itunes-genre", "HTTP 503"))

        assertEquals(emptyList<GenreNode>(), useCase(genreSource = failing).execute("Unknown", "Nobody"))
        assertEquals(emptyList<GenreNode>(), useCase(genreSource = FakeGenreSource(setOf("vaporwave"))).execute("Unknown", "Nobody"))
    }

    @Test
    fun `카탈로그가 비어 있어도 다음 단계로 제안한다`() {
        val artists = ArtistProfileRegistry(listOf(ArtistProfile("Daft Punk", genres = setOf("house"))))

        assertEquals(listOf("house"), ids(useCase(emptyList(), artists = artists).execute("Get Lucky", "Daft Punk")))
    }

    @Test
    fun `곡명이나 가수가 공백이거나 200자를 넘으면 InvalidSeedException이다`() {
        assertFailsWith<InvalidSeedException> { useCase().execute(" ", "Daft Punk") }
        assertFailsWith<InvalidSeedException> { useCase().execute("Get Lucky", "") }
        assertFailsWith<InvalidSeedException> { useCase().execute("a".repeat(201), "Daft Punk") }
    }
}
