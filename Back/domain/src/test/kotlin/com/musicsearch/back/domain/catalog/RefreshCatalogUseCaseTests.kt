package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.GenreMoodTable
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
        object : GenreMoodTable {
            override fun moodOfCategory(category: String) = SparseVector.EMPTY
            override fun moodOverride(genre: String): SparseVector? = null
        },
        RecommendationSettings(),
    )
    private val catalog = InMemoryCatalog()
    private val genreSource = FakeGenreSource()
    private val overrides = FakeOverrides()
    private val snapshots = CatalogSnapshotHolder(CatalogSnapshot(emptyList(), vectorizer))

    private fun useCase(vararg sources: TrackSource) =
        RefreshCatalogUseCase(sources.toList(), genreSource, overrides, catalog, snapshots, vectorizer, clock)

    private fun sourced(
        title: String,
        artist: String = "Artist",
        isrc: String? = null,
        genres: Set<String> = emptySet(),
        chart: ChartEntry? = null,
    ) = SourcedTrack(title, artist, isrc, releaseDate = null, sourceGenres = genres, chart = chart)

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
    fun `곡명이나 아티스트가 빈 곡은 넣지 않는다`() {
        useCase(FakeSource("a", listOf(sourced(" "), sourced("Song", artist = "")))).execute()

        assertTrue(catalog.tracks.isEmpty())
    }

    @Test
    fun `직접 지정 장르가 있는 곡은 외부 조회 없이 스냅샷에서 그 장르를 쓴다`() {
        overrides.table[TrackKey.of("Pinned", "Artist")] = setOf("disco")
        genreSource.recording["Pinned"] = setOf("house")
        genreSource.recording["Other"] = setOf("rock")
        catalog.tracks["key:already|artist"] = catalogTrack("key:already|artist", "Already", genres = setOf("rock"))
        overrides.table[TrackKey.of("Already", "Artist")] = setOf("jazz")

        useCase(FakeSource("a", listOf(sourced("Pinned"), sourced("Other")))).execute()

        assertEquals(listOf("Other"), genreSource.recordingCalls)
        val inSnapshot = snapshots.current().entries.associate { it.track.title to it.track.genres }
        assertEquals(setOf("disco"), inSnapshot["Pinned"])
        assertEquals(setOf("jazz"), inSnapshot["Already"]) // 이미 받은 장르보다 직접 지정이 우선
        assertTrue(catalog.genresOf("Pinned").isEmpty()) // DB에는 쓰지 않는다 (지정을 지우면 외부 장르로 돌아가게)
    }

    @Test
    fun `곡 장르가 없으면 소스 장르를 쓰고 아티스트 장르는 쓰지 않는다`() {
        genreSource.recording["Recorded"] = setOf("house")

        useCase(
            FakeSource(
                "a",
                listOf(
                    sourced("Recorded", artist = "Someone", genres = setOf("Pop")),
                    sourced("Third", artist = "Someone", genres = setOf("Pop")),
                ),
            ),
        ).execute()

        assertEquals(setOf("house"), catalog.genresOf("Recorded"))
        assertEquals(setOf("pop"), catalog.genresOf("Third"))
    }

    @Test
    fun `소스 하나가 실패해도 다른 소스 곡은 저장되고 failedSources에 이름이 남는다`() {
        val failing = FakeSource("apple-chart", emptyList(), SourceUnavailableException(SourceKind.TRACKS, "apple-chart", "HTTP 503"))

        val report = useCase(failing, FakeSource("itunes", listOf(sourced("Song")))).execute()

        assertEquals(listOf("apple-chart"), report.failedSources)
        assertEquals(1, catalog.tracks.size)
    }

    @Test
    fun `한 곡의 장르 조회가 실패해도 나머지는 진행되고 그 곡은 다음 실행에서 다시 조회된다`() {
        genreSource.failingTitles += "Broken"
        genreSource.recording["Fine"] = setOf("house")

        val first = useCase(FakeSource("a", listOf(sourced("Broken"), sourced("Fine")))).execute()
        assertEquals(1, first.genresFilled)
        assertTrue(catalog.genresOf("Broken").isEmpty())

        genreSource.failingTitles.clear()
        genreSource.recording["Broken"] = setOf("rock")
        useCase().execute() // 소스 없이도 장르 미수집 곡을 다시 조회한다

        assertEquals(setOf("rock"), catalog.genresOf("Broken"))
    }

    @Test
    fun `장르 조회가 예상 못 한 예외를 던져도 수집은 끝까지 진행된다`() {
        genreSource.unexpectedFailure = true

        val report = useCase(FakeSource("a", listOf(sourced("Song")))).execute()

        assertEquals(0, report.genresFilled)
        assertEquals(now, catalog.refreshedAt)
        assertEquals(listOf("Song"), snapshots.current().entries.map { it.track.title })
    }

    @Test
    fun `장르를 채우는 동안에도 새 곡이 스냅샷에 들어 있다`() {
        var seenDuringFill: List<String>? = null
        genreSource.onRecording = { seenDuringFill = snapshots.current().entries.map { it.track.title } }

        useCase(FakeSource("a", listOf(sourced("Song")))).execute()

        assertEquals(listOf("Song"), seenDuringFill)
    }

    @Test
    fun `지난 실행에서 부모 조회에 실패한 상위 장르는 다음 실행에서 다시 조회한다`() {
        catalog.tracks["key:a|artist"] = catalogTrack("key:a|artist", "A", genres = setOf("nu-gaze"))
        catalog.parents["nu-gaze"] = setOf("shoegaze") // shoegaze의 부모는 아직 없음
        genreSource.parentsOf["shoegaze"] = setOf("rock")

        useCase().execute()

        assertEquals(listOf("shoegaze", "rock"), genreSource.parentCalls)
    }

    @Test
    fun `처음 보는 장르만 부모를 조회해 저장하고 부모의 부모도 따라간다`() {
        catalog.parents["house"] = setOf("electronic")
        catalog.parents["electronic"] = emptySet()
        genreSource.recording["A"] = setOf("house", "nu-gaze")
        genreSource.parentsOf["nu-gaze"] = setOf("shoegaze")
        genreSource.parentsOf["shoegaze"] = setOf("rock")

        useCase(FakeSource("a", listOf(sourced("A")))).execute()

        assertEquals(listOf("nu-gaze", "shoegaze", "rock"), genreSource.parentCalls)
        assertEquals(setOf("shoegaze"), catalog.parents["nu-gaze"])
        assertEquals(emptySet(), catalog.parents["rock"])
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

    private class FakeGenreSource : GenreSource {
        val recording = mutableMapOf<String, Set<String>>()
        val recordingCalls = mutableListOf<String>()
        val parentsOf = mutableMapOf<String, Set<String>>()
        val failingTitles = mutableSetOf<String>()
        var unexpectedFailure = false
        var onRecording: () -> Unit = {}
        val parentCalls = mutableListOf<String>()

        override fun recordingGenres(isrc: String?, title: String, artist: String): Set<String> {
            recordingCalls += title
            onRecording()
            if (unexpectedFailure) throw IllegalStateException("응답 형식 오류")
            if (title in failingTitles) throw SourceUnavailableException(SourceKind.TRACKS, "musicbrainz", "HTTP 503")
            return recording[title].orEmpty()
        }

        override fun parentGenres(genre: String): Set<String> {
            parentCalls += genre
            return parentsOf[genre].orEmpty()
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
        val parents = linkedMapOf<String, Set<String>>()
        var refreshedAt: Instant? = null

        fun genresOf(title: String) = tracks.values.single { it.title == title }.genres

        override fun loadAll() = tracks.values.toList()

        override fun upsert(tracks: List<CatalogTrack>) = tracks.forEach { this.tracks[it.id] = it }

        override fun recordRanks(ranks: List<ChartRank>) {
            ranks.filterNot { rank -> this.ranks.any { it.trackId == rank.trackId && it.country == rank.country && it.week == rank.week } }
                .let(this.ranks::addAll)
        }

        override fun ranksSince(week: LocalDate) = ranks.filter { !it.week.isBefore(week) }

        override fun tracksWithoutGenres(limit: Int) = tracks.values.filter { it.genres.isEmpty() }.take(limit)

        override fun updateGenres(trackId: String, genres: Set<String>) {
            tracks[trackId] = tracks.getValue(trackId).copy(genres = genres)
        }

        override fun genreParents(): Map<String, Set<String>> = parents.toMap()

        override fun saveGenreParents(genre: String, parents: Set<String>) {
            this.parents[genre] = parents
        }

        override fun lastRefreshedAt() = refreshedAt

        override fun markRefreshed(at: Instant) {
            refreshedAt = at
        }
    }
}
