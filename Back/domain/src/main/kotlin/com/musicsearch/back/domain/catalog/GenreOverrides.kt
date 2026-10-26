package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogTrack

/**
 * 사용자가 직접 지정한 곡 장르 (REC-001 3절). 다른 출처(MusicBrainz, Apple)보다 우선한다.
 * 곡명 표기 차이는 정규화 키로 맞춘다. 지정이 없으면 빈 집합.
 */
interface GenreOverrides {
    fun genresOf(title: String, artist: String): Set<String>
}

/** 지정이 있으면 그 장르로 바꾼 곡. 저장소에는 쓰지 않고 스냅샷을 만들 때만 덮어쓴다(지정을 지우면 원래 장르로 돌아가게) */
fun GenreOverrides.applyTo(track: CatalogTrack): CatalogTrack =
    genresOf(track.title, track.artist).takeIf { it.isNotEmpty() }?.let { track.copy(genres = it) } ?: track
