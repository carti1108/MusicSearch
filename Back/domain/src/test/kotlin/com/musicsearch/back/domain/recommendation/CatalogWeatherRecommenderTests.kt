package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import java.time.Clock
import java.time.Instant
import java.time.LocalTime
import java.time.ZoneOffset
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull

class CatalogWeatherRecommenderTests {

    private val settings = RecommendationSettings(randomize = false)
    private val vectorizer = TrackVectorizer(
        FakeGenreTaxonomy(mapOf("jazz" to "jazz", "metal" to "metal")),
        FakeGenreMoodTable(
            categories = mapOf("jazz" to mapOf("calm" to 1.0), "metal" to mapOf("energetic" to 1.0)),
        ),
        settings,
    )
    private val rain = Weather(WeatherCondition.RAIN, 12.0, "Seoul", "light rain", "10d")
    private val clock = Clock.fixed(Instant.parse("2026-10-25T22:00:00Z"), ZoneOffset.UTC)

    private fun recommender(tracks: List<CatalogTrack>, mapper: WeatherMoodMapper) = CatalogWeatherRecommender(
        snapshots = CatalogSnapshotHolder(CatalogSnapshot(tracks, vectorizer)),
        moodMapper = mapper,
        scoring = NoveltyDecayScoring(settings.lambda),
        selector = TrackSelector(settings, Random(0)),
        clock = clock,
    )

    private val calmMapper = WeatherMoodMapper { _, _ -> SparseVector(mapOf("calm" to 1.0)) }

    @Test
    fun `날씨 무드와 곡 무드의 코사인에 인기도 감쇄를 곱해 고른다`() {
        val tracks = listOf(
            track("B", genres = setOf("jazz"), popularity = 1.0),
            track("C", genres = setOf("metal")),
            track("A", genres = setOf("jazz"), popularity = 0.0),
        )
        assertEquals(listOf("A", "B"), recommender(tracks, calmMapper).recommend(rain, 20).map { it.title })
    }

    @Test
    fun `고정 Clock의 시각을 무드 매퍼에 넘긴다`() {
        var received: LocalTime? = null
        val mapper = WeatherMoodMapper { _, time -> received = time; SparseVector(mapOf("calm" to 1.0)) }
        recommender(listOf(track("A", genres = setOf("jazz"))), mapper).recommend(rain, 20)
        assertEquals(LocalTime.of(22, 0), received)
    }

    @Test
    fun `맞는 곡이 하나도 없으면 TRACKS 소스 실패다`() {
        val e = assertFailsWith<SourceUnavailableException> {
            recommender(listOf(track("C", genres = setOf("metal"))), calmMapper).recommend(rain, 20)
        }
        assertEquals(SourceKind.TRACKS, e.kind)
    }

    @Test
    fun `날씨 무드가 빈 벡터면 TRACKS 소스 실패다`() {
        val empty = WeatherMoodMapper { _, _ -> SparseVector.EMPTY }
        val e = assertFailsWith<SourceUnavailableException> {
            recommender(listOf(track("A", genres = setOf("jazz"))), empty).recommend(rain, 20)
        }
        assertEquals(SourceKind.TRACKS, e.kind)
    }

    @Test
    fun `결과는 CatalogTrack toTrack으로 바뀐 Track이다`() {
        val catalogTrack = track("A", genres = setOf("jazz"))
        val result = recommender(listOf(catalogTrack), calmMapper).recommend(rain, 20).single()
        assertEquals(catalogTrack.toTrack(), result)
        assertNull(result.imageUrl)
    }

    @Test
    fun `limit만큼만 돌려준다`() {
        val tracks = (1..5).map { track("T$it", genres = setOf("jazz")) }
        assertEquals(3, recommender(tracks, calmMapper).recommend(rain, 3).size)
    }
}
