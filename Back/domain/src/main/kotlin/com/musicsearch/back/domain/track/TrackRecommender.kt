package com.musicsearch.back.domain.track

import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.weather.Weather

/**
 * 날씨에 어울리는 곡을 추천하는 포트 (ADR-0002).
 *
 * 입력은 외부 서비스의 개념(태그 등)이 아니라 날씨다. 날씨를 곡으로 바꾸는 방법(태그 매핑, 수치 벡터 등)은
 * 각 어댑터의 세부사항이며, 소스를 바꿀 때는 어댑터를 추가하고 설정만 바꾼다.
 *
 * @param limit 최대 곡 수. 정제 과정에서 이보다 적을 수 있다 (WTR-010)
 * @throws SourceUnavailableException 곡 데이터를 가져올 수 없거나 정제 후 0곡일 때 (WTR-007, WTR-010)
 */
interface TrackRecommender {
    fun recommend(weather: Weather, limit: Int): List<Track>
}
