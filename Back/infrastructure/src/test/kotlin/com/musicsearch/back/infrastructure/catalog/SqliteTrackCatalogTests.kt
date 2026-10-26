package com.musicsearch.back.infrastructure.catalog

import com.musicsearch.back.domain.catalog.ChartRank
import com.musicsearch.back.domain.recommendation.CatalogTrack
import org.junit.jupiter.api.io.TempDir
import java.nio.file.Path
import java.time.Instant
import java.time.LocalDate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SqliteTrackCatalogTests {

    @TempDir
    lateinit var dir: Path

    private val catalog by lazy { SqliteTrackCatalog(dir.resolve("catalog.db")) }

    private fun track(id: String, genres: Set<String> = emptySet(), popularity: Double = 0.0) = CatalogTrack(
        id = id, title = "Title $id", artist = "Artist", isrc = null, mbid = null,
        releaseDate = null, genres = genres, popularity = popularity,
    )

    @Test
    fun `upsert한 곡을 loadAll로 그대로 읽는다`() {
        val full = CatalogTrack("isrc:A", "밤편지", "아이유", "A", "mbid-1", "2017-03-24", setOf("k-pop", "ballad"), 0.42)
        val sparse = track("key:b|artist")

        catalog.upsert(listOf(full, sparse))

        assertEquals(setOf(full, sparse), catalog.loadAll().toSet())
    }

    @Test
    fun `같은 id를 다시 upsert하면 덮어쓴다`() {
        catalog.upsert(listOf(track("a", popularity = 0.1)))
        catalog.upsert(listOf(track("a", popularity = 0.9)))

        assertEquals(listOf(0.9), catalog.loadAll().map { it.popularity })
    }

    @Test
    fun `장르가 빈 곡만 tracksWithoutGenres로 나온다`() {
        catalog.upsert(listOf(track("a", setOf("pop")), track("b"), track("c")))

        assertEquals(setOf("b", "c"), catalog.tracksWithoutGenres(10).map { it.id }.toSet())
        assertEquals(1, catalog.tracksWithoutGenres(1).size)

        catalog.updateGenres("b", setOf("rock"))
        assertEquals(listOf("c"), catalog.tracksWithoutGenres(10).map { it.id })
        assertEquals(setOf("rock"), catalog.loadAll().single { it.id == "b" }.genres)
    }

    @Test
    fun `같은 곡 같은 국가 같은 주의 순위는 한 번만 저장된다`() {
        val week = LocalDate.of(2026, 10, 19)
        catalog.recordRanks(listOf(ChartRank("a", "us", week, 3)))
        catalog.recordRanks(listOf(ChartRank("a", "us", week, 5), ChartRank("a", "gb", week, 1)))

        assertEquals(
            setOf(ChartRank("a", "us", week, 3), ChartRank("a", "gb", week, 1)),
            catalog.ranksSince(week).toSet(),
        )
    }

    @Test
    fun `ranksSince는 그 주 이후만 준다`() {
        val week = LocalDate.of(2026, 10, 19)
        catalog.recordRanks(listOf(ChartRank("old", "us", week.minusWeeks(1), 1), ChartRank("new", "us", week, 1)))

        assertEquals(listOf("new"), catalog.ranksSince(week).map { it.trackId })
    }

    @Test
    fun `markRefreshed 값은 새 인스턴스에서도 읽힌다`() {
        assertNull(catalog.lastRefreshedAt())
        val at = Instant.parse("2026-10-25T04:00:00Z")

        catalog.markRefreshed(at)

        assertEquals(at, SqliteTrackCatalog(dir.resolve("catalog.db")).lastRefreshedAt())
    }

    @Test
    fun `없는 폴더 경로도 만들어서 연다`() {
        val nested = SqliteTrackCatalog(dir.resolve("a/b/catalog.db"))

        assertTrue(nested.loadAll().isEmpty())
    }

    @Test
    fun `저장한 장르 부모 관계를 genreParents로 읽는다`() {
        catalog.saveGenreParents("nu-gaze", setOf("shoegaze"))
        catalog.saveGenreParents("rock", emptySet())

        assertEquals(mapOf("nu-gaze" to setOf("shoegaze"), "rock" to emptySet()), catalog.genreParents())
    }
}
