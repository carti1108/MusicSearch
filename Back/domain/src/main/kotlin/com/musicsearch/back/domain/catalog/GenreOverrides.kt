package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.TrackKey

/** 직접 지정 한 줄: 곡명|아티스트 → 장르 */
data class GenreOverride(val title: String, val artist: String, val genres: Set<String>)

/**
 * 사용자가 직접 지정한 곡 장르 (REC-001 3절). 다른 출처(Discogs, MusicBrainz, Apple)보다 우선하고,
 * 카탈로그에 없는 곡이면 새 곡으로 추가한다. 곡명 표기 차이는 정규화 키로 맞춘다.
 */
interface GenreOverrides {
    /** 지정이 없으면 빈 집합 */
    fun genresOf(title: String, artist: String): Set<String>

    fun all(): List<GenreOverride>
}

/** 지정이 있으면 그 장르로 바꾼 곡. 저장소에는 쓰지 않고 스냅샷을 만들 때만 덮어쓴다(지정을 지우면 원래 장르로 돌아가게) */
fun GenreOverrides.applyTo(track: CatalogTrack): CatalogTrack =
    genresOf(track.title, track.artist).takeIf { it.isNotEmpty() }?.let { track.copy(genres = it) } ?: track

/** 모든 곡에 지정 장르를 덮어쓰고, 카탈로그에 없는 지정 곡은 새 곡(인기도 0)으로 덧붙인다 */
fun GenreOverrides.applyToAll(tracks: List<CatalogTrack>): List<CatalogTrack> {
    val overridden = tracks.map(::applyTo)
    val existingKeys = overridden.map { it.key }.toSet()
    val added = all()
        .filter { TrackKey.of(it.title, it.artist) !in existingKeys }
        .distinctBy { TrackKey.of(it.title, it.artist) }
        .map {
            CatalogTrack(
                id = "key:" + TrackKey.of(it.title, it.artist),
                title = it.title.trim(),
                artist = it.artist.trim(),
                isrc = null,
                mbid = null,
                releaseDate = null,
                genres = it.genres,
                popularity = 0.0,
            )
        }
    return overridden + added
}
