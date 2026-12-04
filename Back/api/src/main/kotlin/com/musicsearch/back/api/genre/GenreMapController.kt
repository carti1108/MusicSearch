package com.musicsearch.back.api.genre

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.recommendation.GenreMap
import com.musicsearch.back.domain.recommendation.GenreMapNode
import com.musicsearch.back.domain.recommendation.GetGenreMapUseCase
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

/**
 * 2D 장르 맵 API (MAP-001, REC-001-B). 기동 때 계산한 세부장르 좌표와 계보·인접 목록을 돌려준다.
 *
 * 활성 세부장르가 0건이면 [ApiExceptionHandler]가 502 `TRACKS_UNAVAILABLE`로 바꾼다 (COM-008).
 */
@RestController
@RequestMapping("/api/v1/genres")
class GenreMapController(
    private val getGenreMap: GetGenreMapUseCase,
) {

    @GetMapping("/map")
    fun map(): GenreMapResponse = getGenreMap.execute().toResponse()
}

/** 장르 맵 응답. 세부장르는 id 순 */
data class GenreMapResponse(
    val genres: List<GenreMapNodeResponse>,
)

data class GenreMapNodeResponse(
    val id: String,
    val displayName: String,
    val categoryId: String,
    val x: Double,
    val y: Double,
    val parentIds: List<String>,
    val neighborIds: List<String>,
)

fun GenreMap.toResponse(): GenreMapResponse = GenreMapResponse(nodes.map { it.toResponse() })

private fun GenreMapNode.toResponse() = GenreMapNodeResponse(id, displayName, categoryId, x, y, parentIds, neighborIds)
