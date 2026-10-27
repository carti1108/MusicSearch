package com.musicsearch.back.api.curation

import com.musicsearch.back.api.weather.toApiValue
import com.musicsearch.back.domain.curation.WeatherCuration
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.weather.Weather

/**
 * 날씨 추천 API의 성공 응답 (WTR-005 스키마). 앱과의 계약서라서 도메인 모델과 분리한다.
 * 값이 없는 필드는 생략하지 않고 null로 내려간다.
 * 추천 곡의 무드 태그(moodTag)는 화면에서 쓰지 않아 포함하지 않는다.
 */
data class WeatherCurationResponse(
    val weather: WeatherResponse,
    val tracks: List<TrackResponse>,
)

data class WeatherResponse(
    val condition: String,
    val temperature: Double,
    val cityName: String,
    val description: String,
    val iconCode: String,
)

data class TrackResponse(
    val id: String,
    val mbid: String?,
    val title: String,
    val artist: String,
    val imageUrl: String?,
    val thumbnailUrl: String?,
    val albumTitle: String?,
    val albumType: String?,
    val releaseDate: String?,
    /** 전환용(폐기 예정). iOS가 [link]로 옮기면 뺀다 (WTR-005) */
    val spotifyUrl: String?,
    val link: LinkResponse?,
)

/** 고른 앱에서 열 주소 (WTR-011). kind는 `track` 또는 `search` */
data class LinkResponse(
    val url: String,
    val kind: String,
)

fun WeatherCuration.toResponse(): WeatherCurationResponse = WeatherCurationResponse(
    weather = weather.toResponse(),
    tracks = tracks.map { it.toResponse() },
)

private fun Weather.toResponse() = WeatherResponse(
    condition = condition.toApiValue(),
    temperature = temperature,
    cityName = cityName,
    description = description,
    iconCode = iconCode,
)

internal fun Track.toResponse() = TrackResponse(
    id = id,
    mbid = mbid,
    title = title,
    artist = artist,
    imageUrl = imageUrl,
    thumbnailUrl = thumbnailUrl,
    albumTitle = albumTitle,
    albumType = albumType,
    releaseDate = releaseDate,
    spotifyUrl = link?.takeIf { it.app == MusicApp.SPOTIFY && it.kind == TrackLink.Kind.TRACK }?.url,
    link = link?.let { LinkResponse(it.url, it.kind.name.lowercase()) },
)
