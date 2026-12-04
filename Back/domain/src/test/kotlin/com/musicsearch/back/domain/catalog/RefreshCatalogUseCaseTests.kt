package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.SparseVector
import com.musicsearch.back.domain.recommendation.TrackKey
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneOffset
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class RefreshCatalogUseCaseTests {

    private val now = Instant.parse("2026-10-25T04:00:00Z") // 일요일
    private val clock = Clock.fixed(now, ZoneOffset.UTC)
    private val thisWeek = LocalDate.of(2026, 10, 19) // 그 주 월요일

    private val vectorizer = TrackVectorizer(
        object : GenreTaxonomy {
            override fun categoryOf(genre: String): String? = null
        },
        RecommendationSettings(),
    )
    private val catalog = InMemoryCatalog()
    private val overrides = FakeOverrides()
    private val snapshots = CatalogSnapshotHolder(CatalogSnapshot(emptyList(), vectorizer))

    private fun useCase(vararg sources: TrackSource) =
        RefreshCatalogUseCase(sources.toList(), catalog, CatalogSnapshotReloader(catalog, overrides, vectorizer, snapshots), clock)

    private fun sourced(
        title: String,
        artist: String = "Artist",
        isrc: String? = null,
        genres: Set<String> = emptySet(),
        chart: ChartEntry? = null,
        artistRank: ArtistRank? = null,
    ) = SourcedTrack(title, artist, isrc, releaseDate = null, sourceGenres = genres, chart = chart, artistRank = artistRank)

    @Test
    fun `ISRC가 같은 곡은 소스가 달라도 하나로 합친다`() {
        val report = useCase(
            FakeSource("a", listOf(sourced("Song", isrc = "ISRC1"))),
            FakeSource("b", listOf(sourced("Song (Live)", isrc = "ISRC1"))),
        ).execute()

        assertEquals(listOf("isrc:ISRC1"), catalog.tracks.keys.toList())
        assertEquals(1, report.added)
    }

    @Test
    fun `ISRC가 없으면 정규화 키로 합친다`() {
        useCase(
            FakeSource("a", listOf(sourced("Get Lucky (feat. Pharrell)", artist = "Daft Punk"))),
            FakeSource("b", listOf(sourced("get lucky", artist = "DAFT PUNK", isrc = "ISRC9"))),
        ).execute()

        val track = catalog.tracks.values.single()
        assertEquals("key:get lucky|daft punk", track.id)
        assertEquals("ISRC9", track.isrc) // 비어 있던 ISRC를 채운다
    }

    @Test
    fun `ISRC가 서로 다르면 정규화 키가 같아도 다른 곡이다`() {
        useCase(
            FakeSource("a", listOf(sourced("Song", isrc = "ISRC1"))),
            FakeSource("b", listOf(sourced("Song - Remastered", isrc = "ISRC2"))),
        ).execute()

        assertEquals(setOf("isrc:ISRC1", "isrc:ISRC2"), catalog.tracks.keys)
    }

    @Test
    fun `ISRC는 앞뒤 공백을 지우고 대문자로 맞추며 빈 값은 없는 것으로 본다`() {
        useCase(
            FakeSource("a", listOf(sourced("One", isrc = " usqx91300108 "), sourced("Two", isrc = " "))),
        ).execute()

        assertEquals(setOf("isrc:USQX91300108", "key:two|artist"), catalog.tracks.keys)
    }

    @Test
    fun `이미 있는 곡은 다시 받아도 updated로 세고 받은 장르는 유지한다`() {
        catalog.tracks["key:song|artist"] = catalogTrack("key:song|artist", "Song", genres = setOf("pop"))

        val report = useCase(FakeSource("a", listOf(sourced("Song")))).execute()

        assertEquals(0, report.added)
        assertEquals(1, report.updated)
        assertEquals(setOf("pop"), catalog.genresOf("Song"))
    }

    @Test
    fun `앨범은 새 곡이면 받은 값을 쓰고 이미 있는 곡이면 비어 있을 때만 채운다`() {
        catalog.tracks["key:kept|artist"] = catalogTrack("key:kept|artist", "Kept").copy(albumId = "1", albumTitle = "First")
        catalog.tracks["key:empty|artist"] = catalogTrack("key:empty|artist", "Empty")
        fun withAlbum(title: String, id: String, album: String) = sourced(title).copy(albumId = id, albumTitle = album)

        useCase(
            FakeSource("a", listOf(withAlbum("Kept", "2", "Second"), withAlbum("Empty", "3", "Third"), withAlbum("New", "4", "Fourth"))),
        ).execute()

        val albums = catalog.tracks.values.associate { it.title to (it.albumId to it.albumTitle) }
        assertEquals("1" to "First", albums["Kept"])
        assertEquals("3" to "Third", albums["Empty"])
        assertEquals("4" to "Fourth", albums["New"])
    }

    @Test
    fun `곡명이나 아티스트가 빈 곡은 넣지 않는다`() {
        useCase(FakeSource("a", listOf(sourced(" "), sourced("Song", artist = "")))).execute()

        assertTrue(catalog.tracks.isEmpty())
    }

    @Test
    fun `직접 지정 장르는 스냅샷에서 덮어쓰고 DB에는 수집원 장르를 남긴다`() {
        overrides.table[TrackKey.of("Pinned", "Artist")] = setOf("disco")
        catalog.tracks["key:already|artist"] = catalogTrack("key:already|artist", "Already", genres = setOf("rock"))
        overrides.table[TrackKey.of("Already", "Artist")] = setOf("jazz")

        useCase(FakeSource("a", listOf(sourced("Pinned", genres = setOf("house"))))).execute()

        val inSnapshot = snapshots.current().entries.associate { it.track.title to it.track.genres }
        assertEquals(setOf("disco"), inSnapshot["Pinned"])
        assertEquals(setOf("jazz"), inSnapshot["Already"]) // 저장된 장르보다 직접 지정이 우선
        assertEquals(setOf("house"), catalog.genresOf("Pinned")) // 지정을 지우면 수집원 장르로 돌아가게
    }

    @Test
    fun `수집원 장르를 소문자로 저장하고 같은 곡이 여러 번 오면 합친다`() {
        useCase(
            FakeSource("a", listOf(sourced("Song", genres = setOf("Pop")))),
            FakeSource("b", listOf(sourced("song", genres = setOf("Dream Pop")))),
        ).execute()

        assertEquals(setOf("pop", "dream pop"), catalog.genresOf("Song"))
    }

    @Test
    fun `이미 있는 곡도 가수 검색으로 받은 장르가 있으면 그 장르로 바꾼다`() {
        catalog.tracks["key:song|artist"] = catalogTrack("key:song|artist", "Song", genres = setOf("rock"))

        useCase(FakeSource("a", listOf(sourced("Song", genres = setOf("dream pop"), artistRank = ArtistRank(1, 1))))).execute()

        assertEquals(setOf("dream pop"), catalog.genresOf("Song"))
    }

    @Test
    fun `소스 하나가 실패해도 다른 소스 곡은 저장되고 failedSources에 이름이 남는다`() {
        val failing = FakeSource("apple-chart", emptyList(), SourceUnavailableException(SourceKind.TRACKS, "apple-chart", "HTTP 503"))

        val report = useCase(failing, FakeSource("itunes", listOf(sourced("Song")))).execute()

        assertEquals(listOf("apple-chart"), report.failedSources)
        assertEquals(1, catalog.tracks.size)
    }

    @Test
    fun `끝나면 차트 순위를 기록하고 인기도를 갱신하고 스냅샷을 교체하고 markRefreshed한다`() {
        useCase(
            FakeSource("apple-chart", listOf(sourced("Hit", chart = ChartEntry("us", 1)), sourced("Deep Cut"))),
        ).execute()

        assertEquals(listOf(ChartRank("key:hit|artist", "us", thisWeek, 1)), catalog.ranks)
        assertEquals(1.0, catalog.tracks.getValue("key:hit|artist").popularity, 1e-9)
        assertEquals(0.0, catalog.tracks.getValue("key:deep cut|artist").popularity)
        assertEquals(setOf("Hit", "Deep Cut"), snapshots.current().entries.map { it.track.title }.toSet())
        assertEquals(now, catalog.refreshedAt)
    }

    @Test
    fun `곡이 아닌 제목은 저장하지 않고 수를 센다`() {
        val report = useCase(FakeSource("a", listOf(sourced("Intro"), sourced("Bonus Track"), sourced("Song")))).execute()

        assertEquals(listOf("Song"), catalog.tracks.values.map { it.title })
        assertEquals(2, report.notSongs)
    }

    @Test
    fun `같은 곡이 여러 표기로 오면 꼬리 없는 제목, 그다음 짧은 제목을 남긴다`() {
        useCase(FakeSource("a", listOf(sourced("Creep (Remastered 2008)"), sourced("Creep"), sourced("Creep - Live")))).execute()

        assertEquals(listOf("Creep"), catalog.tracks.values.map { it.title })
    }

    @Test
    fun `가수별 검색 순서로 0점6에서 0점1까지 인기도를 주고 차트 인기도가 크면 그 값을 쓴다`() {
        useCase(
            FakeSource(
                "itunes",
                listOf(
                    sourced("First", artistRank = ArtistRank(1, 3)),
                    sourced("Middle", artistRank = ArtistRank(2, 3)),
                    sourced("Last", artistRank = ArtistRank(3, 3)),
                    sourced("Only", artist = "Solo", artistRank = ArtistRank(1, 1)),
                ),
            ),
            FakeSource("apple-chart", listOf(sourced("Last", chart = ChartEntry("us", 1)))),
        ).execute()

        val popularity = catalog.tracks.values.associate { it.title to it.popularity }
        assertEquals(0.6, popularity.getValue("First"), 1e-9)
        assertEquals(0.35, popularity.getValue("Middle"), 1e-9)
        assertEquals(1.0, popularity.getValue("Last"), 1e-9) // 이번 주 차트 1위
        assertEquals(0.6, popularity.getValue("Only"), 1e-9)
    }

    @Test
    fun `수집원이 실패한 실행에서는 이번에 못 받은 곡의 검색 순서 인기도를 지우지 않는다`() {
        catalog.tracks["key:old|artist"] = catalogTrack("key:old|artist", "Old").copy(popularity = 0.6)
        val failing = FakeSource("itunes", emptyList(), SourceUnavailableException(SourceKind.TRACKS, "itunes", "HTTP 403"))

        useCase(failing, FakeSource("apple-chart", listOf(sourced("Hit", chart = ChartEntry("us", 1))))).execute()

        assertEquals(0.6, catalog.tracks.getValue("key:old|artist").popularity, 1e-9)
    }

    @Test
    fun `모든 수집원이 성공한 실행에서 못 받은 곡은 차트 인기도만 남는다`() {
        catalog.tracks["key:old|artist"] = catalogTrack("key:old|artist", "Old").copy(popularity = 0.6)

        useCase(FakeSource("itunes", listOf(sourced("New", artistRank = ArtistRank(1, 1))))).execute()

        assertEquals(0.0, catalog.tracks.getValue("key:old|artist").popularity)
    }

    @Test
    fun `차트로만 다시 받은 곡은 저장된 사전 장르를 지우지 않는다`() {
        catalog.tracks["key:song|artist"] = catalogTrack("key:song|artist", "Song", genres = setOf("dream pop", "shoegaze"))

        useCase(FakeSource("apple-chart", listOf(sourced("Song", genres = setOf("Pop"), chart = ChartEntry("us", 3))))).execute()

        assertEquals(setOf("dream pop", "shoegaze", "pop"), catalog.genresOf("Song"))
    }

    @Test
    fun `모든 소스가 실패하면 markRefreshed하지 않는다`() {
        val failing = FakeSource("a", emptyList(), SourceUnavailableException(SourceKind.TRACKS, "a", "HTTP 503"))

        useCase(failing).execute()

        assertNull(catalog.refreshedAt)
    }

    @Test
    fun `마지막 수집이 7일보다 오래됐거나 기록이 없으면 isStale이다`() {
        val useCase = useCase()
        assertTrue(useCase.isStale(Duration.ofDays(7)))

        catalog.refreshedAt = now.minus(Duration.ofDays(6))
        assertFalse(useCase.isStale(Duration.ofDays(7)))

        catalog.refreshedAt = now.minus(Duration.ofDays(8))
        assertTrue(useCase.isStale(Duration.ofDays(7)))
    }

    // --- 가짜 객체 ---

    private fun catalogTrack(id: String, title: String, genres: Set<String> = emptySet()) =
        CatalogTrack(id, title, "Artist", null, null, null, genres, 0.0)

    private class FakeSource(
        override val name: String,
        private val tracks: List<SourcedTrack>,
        private val failure: RuntimeException? = null,
    ) : TrackSource {
        override fun fetch(): List<SourcedTrack> {
            failure?.let { throw it }
            return tracks
        }
    }

    private class FakeOverrides : GenreOverrides {
        val table = mutableMapOf<String, Set<String>>()
        override fun genresOf(title: String, artist: String): Set<String> = table[TrackKey.of(title, artist)].orEmpty()
        override fun all(): List<GenreOverride> = emptyList()
    }

    private class InMemoryCatalog : TrackCatalog {
        val tracks = linkedMapOf<String, CatalogTrack>()
        val ranks = mutableListOf<ChartRank>()
        var refreshedAt: Instant? = null

        fun genresOf(title: String) = tracks.values.single { it.title == title }.genres

        override fun loadAll() = tracks.values.toList()

        override fun upsert(tracks: List<CatalogTrack>) = tracks.forEach { this.tracks[it.id] = it }

        override fun recordRanks(ranks: List<ChartRank>) {
            ranks.filterNot { rank -> this.ranks.any { it.trackId == rank.trackId && it.country == rank.country && it.week == rank.week } }
                .let(this.ranks::addAll)
        }

        override fun ranksSince(week: LocalDate) = ranks.filter { !it.week.isBefore(week) }

        override fun lastRefreshedAt() = refreshedAt

        override fun markRefreshed(at: Instant) {
            refreshedAt = at
        }
    }
}
