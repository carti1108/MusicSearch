package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.InvalidSeedException
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.TrackKey
import com.musicsearch.back.domain.track.TrackMetadataEnricher

/**
 * 시드 곡으로 디깅 결과를 만든다 (DIG-001, WTR-006).
 *
 * 시드 검증 -> 캐시 Hit면 반환 -> 추천 20곡 -> 보강 -> 저장 -> 반환. 날씨 경로와 같은 캐시 규칙이다.
 */
class FindSimilarTracksUseCase(
    private val recommender: SimilarTrackRecommender,
    private val metadataEnricher: TrackMetadataEnricher,
    private val cache: SimilarTracksCache,
) {

    /**
     * @throws InvalidSeedException 곡명이나 아티스트가 공백이거나 200자를 넘을 때 (캐시를 거치지 않음)
     * @throws SourceUnavailableException 추천할 수 없을 때 (결과를 캐시하지 않음)
     */
    fun execute(title: String, artist: String): SimilarTracks {
        if (title.isBlank() || artist.isBlank()) throw InvalidSeedException("시드 곡명과 아티스트가 필요함")
        // 아주 긴 값이 그대로 캐시 키와 외부 검색어가 되지 않게 한다
        if (title.length > MAX_SEED_LENGTH || artist.length > MAX_SEED_LENGTH) throw InvalidSeedException("시드가 너무 김")
        val seedKey = TrackKey.of(title, artist)
        // 캐시는 정규화 키로 공유하지만 시드 표기는 이번 요청의 것을 돌려준다
        cache.get(seedKey)?.let { return it.copy(seedTitle = title, seedArtist = artist) }

        val recommended = recommender.recommend(title, artist, CurateMusicForWeatherUseCase.TRACK_LIMIT)
        val enriched = metadataEnricher.enrich(recommended)

        val result = SimilarTracks(title, artist, enriched)
        cache.put(seedKey, result, CurationTtl.of(recommended, enriched))
        return result
    }

    companion object {
        const val MAX_SEED_LENGTH = 200
    }
}
