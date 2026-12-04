package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.WeatherCuration
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition

/**
 * 캐시에 저장하는 JSON의 v3 모양 (v2의 spotifyUrl을 앱별 link로 바꿈) (WTR-006 키 형식 버전).
 *
 * 도메인 모델을 그대로 저장하지 않는 이유: 도메인에 필드가 늘면 캐시 형식이 몰래 바뀐다.
 * 이 클래스의 모양을 바꿀 때는 키 버전(v3)도 함께 올린다.
 */
internal data class CachedCurationV3(
    val weather: CachedWeather,
    val tracks: List<CachedTrack>,
) {
    data class CachedWeather(
        val condition: String,
        val temperature: Double,
        val cityName: String,
        val description: String,
        val iconCode: String,
    )

    data class CachedTrack(
        val id: String,
        val title: String,
        val artist: String,
        val mbid: String? = null,
        val imageUrl: String? = null,
        val thumbnailUrl: String? = null,
        val albumTitle: String? = null,
        val albumType: String? = null,
        val releaseDate: String? = null,
        val link: CachedLink? = null,
    ) {
        fun toDomain(): Track = Track(
            id = id,
            title = title,
            artist = artist,
            mbid = mbid,
            imageUrl = imageUrl,
            thumbnailUrl = thumbnailUrl,
            albumTitle = albumTitle,
            albumType = albumType,
            releaseDate = releaseDate,
            link = link?.toDomain(),
        )

        companion object {
            fun from(track: Track): CachedTrack = CachedTrack(
                id = track.id,
                title = track.title,
                artist = track.artist,
                mbid = track.mbid,
                imageUrl = track.imageUrl,
                thumbnailUrl = track.thumbnailUrl,
                albumTitle = track.albumTitle,
                albumType = track.albumType,
                releaseDate = track.releaseDate,
                link = track.link?.let(CachedLink::from),
            )
        }
    }

    /** 앱과 종류는 enum 이름으로 저장한다 */
    data class CachedLink(val app: String, val url: String, val kind: String) {
        /** @throws IllegalArgumentException 알 수 없는 앱·종류 (캐시 Miss로 처리된다) */
        fun toDomain(): TrackLink = TrackLink(MusicApp.valueOf(app), url, TrackLink.Kind.valueOf(kind))

        companion object {
            fun from(link: TrackLink) = CachedLink(link.app.name, link.url, link.kind.name)
        }
    }

    /** @throws IllegalArgumentException 알 수 없는 날씨 상태·앱·링크 종류 값 (캐시 Miss로 처리된다) */
    fun toDomain(): WeatherCuration = WeatherCuration(
        weather = Weather(
            condition = WeatherCondition.valueOf(weather.condition),
            temperature = weather.temperature,
            cityName = weather.cityName,
            description = weather.description,
            iconCode = weather.iconCode,
        ),
        tracks = tracks.map(CachedTrack::toDomain),
    )

    companion object {
        fun from(curation: WeatherCuration): CachedCurationV3 = CachedCurationV3(
            weather = CachedWeather(
                condition = curation.weather.condition.name,
                temperature = curation.weather.temperature,
                cityName = curation.weather.cityName,
                description = curation.weather.description,
                iconCode = curation.weather.iconCode,
            ),
            tracks = curation.tracks.map(CachedTrack::from),
        )
    }
}
