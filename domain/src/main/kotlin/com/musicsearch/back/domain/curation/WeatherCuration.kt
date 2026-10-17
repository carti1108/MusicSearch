package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.weather.Weather

/** 날씨 기반 추천 결과: 날씨 요약 + 정제·보강된 곡 목록 (WTR-005) */
data class WeatherCuration(
    val weather: Weather,
    val tracks: List<Track>,
)
