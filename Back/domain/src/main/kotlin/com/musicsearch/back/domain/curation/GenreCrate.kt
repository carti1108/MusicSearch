package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import java.time.Duration

/** 세부장르 크레이트: 대표 앨범 최대 10건과 곡 최대 20곡 (REC-001-D, MAP-002) */
data class GenreCrate(
    val genreId: String,
    val genreName: String,
    val albums: List<CrateAlbum>,
    val tracks: List<Track>,
)

/** @property imageUrl 고른 앱으로 대표곡이 보강됐을 때만 있다 */
data class CrateAlbum(
    val id: String,
    val title: String,
    val artist: String,
    val imageUrl: String? = null,
)

/** 장르 id가 공백이거나 너무 길다 (COM-008 `INVALID_REQUEST`) */
class InvalidGenreIdException(message: String) : RuntimeException(message)

/** 장르 사전에 없는 장르 id (COM-008 `GENRE_NOT_FOUND`) */
class GenreNotFoundException(genreId: String) : RuntimeException("장르 사전에 없음: $genreId")

/**
 * 크레이트 캐시 포트. 키는 고른 앱과 장르 id다.
 *
 * 약속: 예외를 던지지 않는다 (fail-open). 쓸 수 없으면 조회는 null, 저장은 무시한다.
 */
interface GenreCrateCache {
    fun get(genreId: String, app: MusicApp): GenreCrate?

    fun put(genreId: String, app: MusicApp, crate: GenreCrate, ttl: Duration)
}
