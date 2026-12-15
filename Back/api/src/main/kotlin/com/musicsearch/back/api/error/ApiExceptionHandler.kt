package com.musicsearch.back.api.error

import com.musicsearch.back.domain.search.InvalidSearchRequestException
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.curation.GenreNotFoundException
import com.musicsearch.back.domain.curation.InvalidGenreIdException
import com.musicsearch.back.domain.recommendation.InvalidSeedException
import com.musicsearch.back.domain.track.InvalidMusicAppException
import org.slf4j.LoggerFactory
import org.springframework.http.HttpStatus
import org.springframework.http.ResponseEntity
import org.springframework.http.converter.HttpMessageNotReadableException
import org.springframework.web.ErrorResponse
import org.springframework.web.HttpRequestMethodNotSupportedException
import org.springframework.web.bind.MissingServletRequestParameterException
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException
import org.springframework.web.servlet.NoHandlerFoundException
import org.springframework.web.servlet.resource.NoResourceFoundException

/**
 * 모든 실패를 COM-008 형식(`{code, message}`)으로 바꾸는 한 곳.
 *
 * 외부 API의 상태 코드, 예외 메시지, 스택 트레이스는 응답에 넣지 않고 서버 로그에만 남긴다 (COM-005).
 */
@RestControllerAdvice
class ApiExceptionHandler {

    @ExceptionHandler(
        MissingServletRequestParameterException::class,
        HttpMessageNotReadableException::class,
        MethodArgumentTypeMismatchException::class,
        InvalidSeedException::class,
        InvalidMusicAppException::class,
        InvalidGenreIdException::class,
        InvalidSearchRequestException::class,
    )
    fun invalidRequest(e: Exception): ResponseEntity<ErrorBody> = respond(ApiError.INVALID_REQUEST)

    @ExceptionHandler(
        NoResourceFoundException::class,
        NoHandlerFoundException::class,
        HttpRequestMethodNotSupportedException::class,
    )
    fun notFound(e: Exception): ResponseEntity<ErrorBody> = respond(ApiError.NOT_FOUND)

    @ExceptionHandler(GenreNotFoundException::class)
    fun genreNotFound(e: GenreNotFoundException): ResponseEntity<ErrorBody> = respond(ApiError.GENRE_NOT_FOUND)

    @ExceptionHandler(SourceUnavailableException::class)
    fun sourceUnavailable(e: SourceUnavailableException): ResponseEntity<ErrorBody> {
        // 자세한 이유는 어댑터가 이미 로그로 남겼다. 응답에는 어떤 종류가 실패했는지만 코드로 알린다
        val error = when (e.kind) {
            SourceKind.TRACKS -> ApiError.TRACKS_UNAVAILABLE
            SourceKind.METADATA -> ApiError.INTERNAL_ERROR
            SourceKind.SEARCH -> ApiError.SEARCH_UNAVAILABLE
        }
        return respond(error)
    }

    @ExceptionHandler(Exception::class)
    fun unexpected(e: Exception): ResponseEntity<ErrorBody> {
        // Spring이 만든 4xx(지원하지 않는 Accept 등)는 요청 문제로, 나머지는 서버 오류로 본다
        if (e is ErrorResponse && e.statusCode.is4xxClientError) return respond(ApiError.INVALID_REQUEST)
        log.error("예상하지 못한 오류", e)
        return respond(ApiError.INTERNAL_ERROR)
    }

    private fun respond(error: ApiError): ResponseEntity<ErrorBody> =
        ResponseEntity.status(error.status).body(ErrorBody(error.name, error.message))

    private companion object {
        val log = LoggerFactory.getLogger(ApiExceptionHandler::class.java)
    }
}

/** 에러 응답 본문 (COM-008) */
data class ErrorBody(
    val code: String,
    val message: String,
)

/** COM-008의 에러 코드 표. 새 코드는 정책을 개정해서 추가한다 */
enum class ApiError(val status: HttpStatus, val message: String) {
    INVALID_REQUEST(HttpStatus.BAD_REQUEST, "요청 형식이 올바르지 않습니다."),
    NOT_FOUND(HttpStatus.NOT_FOUND, "요청한 기능을 찾을 수 없습니다."),
    GENRE_NOT_FOUND(HttpStatus.NOT_FOUND, "요청한 장르를 찾을 수 없습니다."),
    TRACKS_UNAVAILABLE(HttpStatus.BAD_GATEWAY, "추천 곡을 불러오지 못했습니다."),
    SEARCH_UNAVAILABLE(HttpStatus.BAD_GATEWAY, "검색 결과를 불러오지 못했습니다."),
    INTERNAL_ERROR(HttpStatus.INTERNAL_SERVER_ERROR, "일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요."),
}
