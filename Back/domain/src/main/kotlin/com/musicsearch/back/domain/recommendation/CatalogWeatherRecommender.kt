package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackRecommender
import com.musicsearch.back.domain.weather.Weather
import java.time.Clock
import java.time.LocalTime

/**
 * 카탈로그 기반 날씨 추천 (REC-001). 날씨 무드와 곡 무드의 코사인 → 신선도 보정 → 다양성 선택.
 * 시각은 서버 시간대 기준이다.
 */
class CatalogWeatherRecommender(
    private val snapshots: CatalogSnapshotHolder,
    private val moodMapper: WeatherMoodMapper,
    private val scoring: ScoringPolicy,
    private val selector: TrackSelector,
    private val clock: Clock,
) : TrackRecommender {

    override fun recommend(weather: Weather, limit: Int): List<Track> {
        val snapshot = snapshots.current()
        val mood = moodMapper.moodOf(weather, LocalTime.now(clock))
        if (mood.isZero()) throw unavailable("날씨 무드 없음: ${weather.condition}")

        val candidates = snapshot.entries.map {
            Scored(it.track, scoring.score(mood.cosine(it.moodVector), it.track.popularity))
        }
        val picked = selector.select(candidates, limit)
        if (picked.isEmpty()) throw unavailable("날씨 무드에 맞는 곡 없음: ${weather.condition}")
        return picked.map(CatalogTrack::toTrack)
    }

    private fun unavailable(reason: String) = SourceUnavailableException(SourceKind.TRACKS, SOURCE, reason)

    private companion object {
        const val SOURCE = "catalog-weather"
    }
}
