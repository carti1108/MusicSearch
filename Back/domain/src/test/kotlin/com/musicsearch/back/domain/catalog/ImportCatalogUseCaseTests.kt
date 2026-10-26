package com.musicsearch.back.domain.catalog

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
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneOffset
import kotlin.math.ln
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class ImportCatalogUseCaseTests {

    private val now = Instant.parse("2026-10-26T04:00:00Z")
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
    private val snapshots = CatalogSnapshotHolder(CatalogSnapshot(emptyList(), vectorizer))
    private val overrides = FakeOverrides()
    private val reloader = CatalogSnapshotReloader(catalog, overrides, vectorizer, snapshots)
    private val useCase = ImportCatalogUseCase(SeedArtistSelection(listOf("Daft Punk", "IU")), catalog, reloader, Clock.fixed(now, ZoneOffset.UTC))

    private fun release(
        artists: List<String>,
        tracks: List<SourceTrack>,
        genres: Set<String> = setOf("Electronic", "House"),
        releaseDate: String? = "2013-05-17",
    ) = SourceRelease(artists.map { SourceArtist(it) }, genres, releaseDate, tracks, grouped = true) // 기본은 정식 묶음 발매

    private fun releaseOf(
        artists: List<SourceArtist>,
        tracks: List<SourceTrack>,
        genres: Set<String> = setOf("Electronic", "House"),
        releaseDate: String? = "2013-05-17",
    ) = SourceRelease(artists, genres, releaseDate, tracks, grouped = true)

    private fun source(vararg releases: SourceRelease) = object : CatalogImportSource {
        var readLimit: Int? = -1
        override fun forEachRelease(limit: Int?, action: (SourceRelease) -> Unit) {
            readLimit = limit
            (if (limit == null) releases.toList() else releases.take(limit)).forEach(action)
        }
    }

    @Test
    fun `선택 기준에 맞는 아티스트의 곡만 옮기고 장르는 소문자로 넣는다`() {
        val report = useCase.execute(
            source(
                release(listOf("Daft Punk"), listOf(SourceTrack("Get Lucky"), SourceTrack("Instant Crush"))),
                release(listOf("Nobody Known"), listOf(SourceTrack("Other Song"))),
            ),
        )

        assertEquals(setOf("Get Lucky", "Instant Crush"), catalog.tracks.values.map { it.title }.toSet())
        assertEquals(setOf("electronic", "house"), catalog.tracks.getValue("key:get lucky|daft punk").genres)
        assertEquals(2, report.releasesRead)
        assertEquals(1, report.releasesSelected)
        assertEquals(2, report.added)
    }

    @Test
    fun `같은 곡이 여러 발매에 있으면 장르를 합치고 가장 이른 발매일을 남긴다`() {
        useCase.execute(
            source(
                release(listOf("Daft Punk"), listOf(SourceTrack("Get Lucky")), setOf("Electronic", "Disco"), "2013-05-17"),
                release(listOf("Daft Punk"), listOf(SourceTrack("Get Lucky (Radio Edit)")), setOf("Funk / Soul"), "2013-04-19"),
            ),
        )

        val track = catalog.tracks.values.single()
        assertEquals(setOf("electronic", "disco", "funk / soul"), track.genres)
        assertEquals("2013-04-19", track.releaseDate)
    }

    @Test
    fun `컴필레이션은 트랙별 아티스트로 판단한다`() {
        useCase.execute(
            source(
                release(
                    listOf("Various"),
                    listOf(SourceTrack("Get Lucky", listOf(SourceArtist("Daft Punk"))), SourceTrack("Someone Else's Song", listOf(SourceArtist("Stranger")))),
                ),
            ),
        )

        assertEquals(listOf("Get Lucky"), catalog.tracks.values.map { it.title })
        assertEquals("Daft Punk", catalog.tracks.values.single().artist)
    }

    @Test
    fun `구분 번호가 붙은 동명이인은 시드에 번호까지 적었을 때만 옮긴다`() {
        val selection = ImportCatalogUseCase(
            SeedArtistSelection(listOf("Phoenix", "Dave (69)")), catalog, reloader, Clock.fixed(now, ZoneOffset.UTC),
        )

        selection.execute(
            source(
                releaseOf(listOf(SourceArtist("Phoenix")), listOf(SourceTrack("Lisztomania"))),
                releaseOf(listOf(SourceArtist("Phoenix", variant = "8")), listOf(SourceTrack("Other Phoenix Song"))),
                releaseOf(listOf(SourceArtist("Dave")), listOf(SourceTrack("Wrong Dave Song"))),
                releaseOf(listOf(SourceArtist("Dave", variant = "69")), listOf(SourceTrack("Starlight"))),
            ),
        )

        assertEquals(setOf("Lisztomania", "Starlight"), catalog.tracks.values.map { it.title }.toSet())
        assertEquals("Dave", catalog.tracks.values.single { it.title == "Starlight" }.artist) // 저장 이름에는 번호가 없다
    }

    @Test
    fun `비공식 영상 전용 비음악 시험용 발매는 옮기지 않고 사유별로 센다`() {
        val report = useCase.execute(
            source(
                release(listOf("Daft Punk"), listOf(SourceTrack("Official Song"))),
                release(listOf("Daft Punk"), listOf(SourceTrack("Bootleg Song"))).copy(official = false),
                release(listOf("Daft Punk"), listOf(SourceTrack("Concert Song"))).copy(videoOnly = true),
                release(listOf("Daft Punk"), listOf(SourceTrack("Spoken Song"))).copy(nonMusic = true),
                release(listOf("Daft Punk"), listOf(SourceTrack("Test Press Song"))).copy(nonRetail = true),
                release(listOf("Nobody Known"), listOf(SourceTrack("Other"))).copy(videoOnly = true), // 시드 밖은 세지 않는다
            ),
        )

        assertEquals(listOf("Official Song"), catalog.tracks.values.map { it.title })
        assertEquals(mapOf("unofficial" to 1, "video-only" to 1, "non-music" to 1, "non-retail" to 1), report.excluded)
        assertEquals(listOf("Daft Punk — Concert Song"), report.samples["video-only"])
    }

    @Test
    fun `정식 유통 흔적이 없는 곡은 빼고 묶음 발매에 실렸거나 두 발매 이상이면 남긴다`() {
        val report = useCase.execute(
            source(
                release(listOf("IU"), listOf(SourceTrack("Self Released Demo"))).copy(grouped = false),
                release(listOf("IU"), listOf(SourceTrack("Album Song"))), // grouped = true
                release(listOf("IU"), listOf(SourceTrack("Two Singles"))).copy(grouped = false),
                release(listOf("IU"), listOf(SourceTrack("Two Singles"))).copy(grouped = false),
            ),
        )

        assertEquals(setOf("Album Song", "Two Singles"), catalog.tracks.values.map { it.title }.toSet())
        assertEquals(1, report.excluded["no-distribution"])
    }

    @Test
    fun `데모로만 있는 곡은 빼고 정식 제목이 함께 있으면 정식 제목으로 남긴다`() {
        val report = useCase.execute(
            source(
                release(listOf("IU"), listOf(SourceTrack("Only Demo (Demo)"), SourceTrack("Real Song - Demo Version"))),
                release(listOf("IU"), listOf(SourceTrack("Real Song"))),
            ),
        )

        assertEquals(listOf("Real Song"), catalog.tracks.values.map { it.title })
        assertEquals(1, report.excluded["demo-only"])
    }

    @Test
    fun `같은 곡은 꼬리 없는 제목을 남기고 없으면 더 많이 실린 제목을 남긴다`() {
        useCase.execute(
            source(
                release(listOf("Daft Punk"), listOf(SourceTrack("Get Lucky (Live At Coachella)"))),
                release(listOf("Daft Punk"), listOf(SourceTrack("Get Lucky"))),
                release(listOf("IU"), listOf(SourceTrack("Blueming (Live)"))),
                release(listOf("IU"), listOf(SourceTrack("Blueming [Live Ver.]"))),
                release(listOf("IU"), listOf(SourceTrack("Blueming [Live Ver.]"))),
            ),
        )

        assertEquals(setOf("Get Lucky", "Blueming [Live Ver.]"), catalog.tracks.values.map { it.title }.toSet())
    }

    @Test
    fun `아티스트당 실린 발매 수가 많은 상위 N곡만 남기고 발매 수로 인기도를 정한다`() {
        val useCase = ImportCatalogUseCase(
            SeedArtistSelection(listOf("Daft Punk", "IU")), catalog, reloader, Clock.fixed(now, ZoneOffset.UTC), maxTracksPerArtist = 2,
        )

        useCase.execute(
            source(
                release(listOf("Daft Punk"), listOf(SourceTrack("Hit"), SourceTrack("Deep Cut"), SourceTrack("Hit"))), // 같은 발매 안 중복은 한 번
                release(listOf("Daft Punk"), listOf(SourceTrack("Hit"), SourceTrack("Second"))),
                release(listOf("Daft Punk"), listOf(SourceTrack("Hit (Remastered)"), SourceTrack("Second"))),
                release(listOf("IU"), listOf(SourceTrack("밤편지"))),
            ),
        )

        val byTitle = catalog.tracks.values.associateBy { it.title }
        assertEquals(setOf("Hit", "Second", "밤편지"), byTitle.keys) // Deep Cut(1회)은 상한 2곡 밖
        assertEquals(1.0, byTitle.getValue("Hit").popularity, 1e-9) // 3회 = 최댓값
        assertEquals(ln(3.0) / ln(4.0), byTitle.getValue("Second").popularity, 1e-9) // 2회
        assertEquals(ln(2.0) / ln(4.0), byTitle.getValue("밤편지").popularity, 1e-9) // 1회
    }

    @Test
    fun `이미 있는 곡은 장르를 합치고 ISRC는 유지하며 인기도는 기존 값과 발매 수 인기도 중 큰 쪽이다`() {
        catalog.tracks["isrc:A"] = CatalogTrack("isrc:A", "Get Lucky", "Daft Punk", "A", null, "2013-04-19", setOf("disco"), 0.7)

        val report = useCase.execute(source(release(listOf("Daft Punk"), listOf(SourceTrack("Get Lucky")))))

        val track = catalog.tracks.getValue("isrc:A")
        assertEquals(setOf("disco", "electronic", "house"), track.genres)
        assertEquals(1.0, track.popularity) // 발매 1회뿐이라 발매 수 인기도가 최댓값 1.0 > 기존 0.7
        assertEquals(1, catalog.tracks.size)
        assertEquals(0, report.added)
        assertEquals(1, report.updated)
    }

    @Test
    fun `limit을 주면 원본에 그대로 넘겨 앞부분만 읽는다`() {
        val source = source(
            release(listOf("Daft Punk"), listOf(SourceTrack("One"))),
            release(listOf("Daft Punk"), listOf(SourceTrack("Two"))),
        )

        useCase.execute(source, limit = 1)

        assertEquals(1, source.readLimit)
        assertEquals(listOf("One"), catalog.tracks.values.map { it.title })
    }

    @Test
    fun `끝나면 스냅샷을 교체하고 가져온 시각을 남긴다`() {
        useCase.execute(source(release(listOf("IU"), listOf(SourceTrack("밤편지")))))

        assertEquals(listOf("밤편지"), snapshots.current().entries.map { it.track.title })
        assertEquals(now, catalog.refreshedAt)
    }

    @Test
    fun `곡명이 비었거나 곡이 아닌 제목인 트랙은 건너뛴다`() {
        useCase.execute(source(release(listOf("IU"), listOf(SourceTrack(" "), SourceTrack("Bonus Tracks"), SourceTrack("Intro"), SourceTrack("밤편지")))))

        assertEquals(1, catalog.tracks.size)
    }

    // --- 직접 지정 표로 새 곡 추가 (CatalogSnapshotReloader) ---

    @Test
    fun `직접 지정 표의 곡은 장르를 덮어쓰고 카탈로그에 없으면 새 곡으로 스냅샷에 넣는다`() {
        catalog.tracks["key:get lucky|daft punk"] =
            CatalogTrack("key:get lucky|daft punk", "Get Lucky", "Daft Punk", null, null, null, setOf("house"), 0.0)
        overrides.entries += GenreOverride("Get Lucky", "Daft Punk", setOf("disco"))
        overrides.entries += GenreOverride("Brand New", "New Artist", setOf("dream pop"))

        reloader.reload()

        val inSnapshot = snapshots.current().entries.associate { it.track.title to it.track }
        assertEquals(setOf("disco"), inSnapshot.getValue("Get Lucky").genres)
        val added = inSnapshot.getValue("Brand New")
        assertEquals("key:" + TrackKey.of("Brand New", "New Artist"), added.id)
        assertEquals(setOf("dream pop"), added.genres)
        assertTrue(catalog.tracks.keys.none { it.contains("brand new") }) // 저장소에는 쓰지 않는다
    }

    // --- 가짜 객체 ---

    private class FakeOverrides : GenreOverrides {
        val entries = mutableListOf<GenreOverride>()
        override fun genresOf(title: String, artist: String): Set<String> =
            entries.firstOrNull { TrackKey.of(it.title, it.artist) == TrackKey.of(title, artist) }?.genres.orEmpty()
        override fun all(): List<GenreOverride> = entries
    }

    private class InMemoryCatalog : TrackCatalog {
        val tracks = linkedMapOf<String, CatalogTrack>()
        var refreshedAt: Instant? = null

        override fun loadAll() = tracks.values.toList()
        override fun upsert(tracks: List<CatalogTrack>) = tracks.forEach { this.tracks[it.id] = it }
        override fun recordRanks(ranks: List<ChartRank>) = Unit
        override fun ranksSince(week: LocalDate) = emptyList<ChartRank>()
        override fun tracksWithoutGenres(limit: Int) = tracks.values.filter { it.genres.isEmpty() }.take(limit)
        override fun updateGenres(trackId: String, genres: Set<String>) {
            tracks[trackId] = tracks.getValue(trackId).copy(genres = genres)
        }
        override fun genreParents(): Map<String, Set<String>> = emptyMap()
        override fun saveGenreParents(genre: String, parents: Set<String>) = Unit
        override fun lastRefreshedAt() = refreshedAt
        override fun markRefreshed(at: Instant) {
            refreshedAt = at
        }
    }
}
