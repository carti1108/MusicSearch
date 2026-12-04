package com.musicsearch.back.api.curation

import com.musicsearch.back.domain.track.Track

/**
 * 추천 곡 응답 (WTR-005 스키마 계승). 앱과의 계약서라서 도메인 모델과 분리한다.
 * 값이 없는 필드는 생략하지 않고 null로 내려간다.
 */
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
    val link: LinkResponse?,
)

/** 고른 앱에서 열 주소 (WTR-011). kind는 `track` 또는 `search` */
data class LinkResponse(
    val url: String,
    val kind: String,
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
    link = link?.let { LinkResponse(it.url, it.kind.name.lowercase()) },
)
