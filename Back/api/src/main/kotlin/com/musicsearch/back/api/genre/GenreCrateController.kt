package com.musicsearch.back.api.genre

import com.musicsearch.back.api.curation.TrackResponse
import com.musicsearch.back.api.curation.toResponse
import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.curation.CrateAlbum
import com.musicsearch.back.domain.curation.GenreCrate
import com.musicsearch.back.domain.curation.GetGenreCrateUseCase
import com.musicsearch.back.domain.track.MusicApp
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

/**
 * 세부장르 크레이트 API (MAP-002, REC-001-D). 대표 앨범 최대 10건과 [TrackResponse] 형식의 곡 최대 20곡을 돌려준다.
 *
 * 공백·100자 초과 id와 모르는 `app`은 400, 사전에 없는 장르는 404, 곡 0곡은 502로 [ApiExceptionHandler]가 바꾼다 (COM-008).
 */
@RestController
@RequestMapping("/api/v1/genres")
class GenreCrateController(
    private val getGenreCrate: GetGenreCrateUseCase,
) {

    @GetMapping("/{genreId}/crate")
    fun crate(
        @PathVariable("genreId") genreId: String,
        @RequestParam("app", required = false) app: String?,
    ): GenreCrateResponse = getGenreCrate.execute(genreId, MusicApp.of(app)).toResponse()
}

data class GenreCrateResponse(
    val genre: CrateGenreResponse,
    val albums: List<CrateAlbumResponse>,
    val tracks: List<TrackResponse>,
)

data class CrateGenreResponse(val id: String, val displayName: String)

/** `imageUrl`은 고른 앱으로 보강됐을 때만 값이 있다 */
data class CrateAlbumResponse(val id: String, val title: String, val artist: String, val imageUrl: String?)

fun GenreCrate.toResponse(): GenreCrateResponse = GenreCrateResponse(
    genre = CrateGenreResponse(genreId, genreName),
    albums = albums.map { it.toResponse() },
    tracks = tracks.map { it.toResponse() },
)

private fun CrateAlbum.toResponse() = CrateAlbumResponse(id, title, artist, imageUrl)
