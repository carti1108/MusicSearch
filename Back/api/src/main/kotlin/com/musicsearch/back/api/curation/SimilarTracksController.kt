package com.musicsearch.back.api.curation

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.track.MusicApp
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

/**
 * 시드 곡 기반 디깅 API (DIG-001, REC-001). 날씨 추천과 같은 곡 형식으로 최대 20곡을 돌려준다.
 *
 * `title`, `artist`가 없으면 Spring이, 공백이면 UseCase가 거부한다. 모든 실패는 [ApiExceptionHandler]가 COM-008 형식으로 바꾼다.
 */
@RestController
@RequestMapping("/api/v1/curation")
class SimilarTracksController(
    private val findSimilarTracks: FindSimilarTracksUseCase,
) {

    @GetMapping("/similar")
    fun similar(
        @RequestParam("title") title: String,
        @RequestParam("artist") artist: String,
        @RequestParam("app", required = false) app: String?,
    ): SimilarTracksResponse = findSimilarTracks.execute(title, artist, MusicApp.of(app)).toResponse()
}

/** 디깅 API의 성공 응답. 시드는 요청 표기 그대로, 곡은 날씨 추천과 같은 [TrackResponse] */
data class SimilarTracksResponse(
    val seed: SeedResponse,
    val tracks: List<TrackResponse>,
)

data class SeedResponse(
    val title: String,
    val artist: String,
)

fun SimilarTracks.toResponse(): SimilarTracksResponse = SimilarTracksResponse(
    seed = SeedResponse(seedTitle, seedArtist),
    tracks = tracks.map { it.toResponse() },
)
