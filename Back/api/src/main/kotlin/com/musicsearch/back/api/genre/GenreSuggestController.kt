package com.musicsearch.back.api.genre

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.recommendation.GenreNode
import com.musicsearch.back.domain.recommendation.SuggestTrackGenresUseCase
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

/**
 * 곡·앨범 아카이브 기록 때 쓰는 세부장르 제안 API (REC-001-E, ARC-015). 앨범이면 `title`에 앨범 제목을 보낸다.
 *
 * 필드 누락·깨진 JSON·공백·200자 초과는 [ApiExceptionHandler]가 400 `INVALID_REQUEST`로 바꾼다 (COM-008).
 * 어디에서도 찾지 못하면 200과 빈 목록이다.
 */
@RestController
@RequestMapping("/api/v1/genres")
class GenreSuggestController(
    private val suggestTrackGenres: SuggestTrackGenresUseCase,
) {

    @PostMapping("/suggest")
    fun suggest(@RequestBody request: GenreSuggestRequest): GenreSuggestResponse =
        GenreSuggestResponse(suggestTrackGenres.execute(request.title, request.artist).map { it.toSuggestion() })
}

data class GenreSuggestRequest(val title: String, val artist: String)

/** 세부장르는 id 순 */
data class GenreSuggestResponse(val suggestedGenres: List<GenreSuggestionResponse>)

data class GenreSuggestionResponse(val id: String, val displayName: String, val categoryId: String)

private fun GenreNode.toSuggestion() = GenreSuggestionResponse(id, displayName, categoryId)
