package com.musicsearch.back.common

/**
 * 외부 API 호출 실패 (WTR-007, COM-006).
 *
 * 원인 예외(cause)와 요청 URL은 의도적으로 담지 않는다.
 * OpenWeatherMap은 키를 URL 쿼리(appid)로 받아서, 원인 예외 메시지에 키가 그대로 노출된다 (COM-005).
 */
class ExternalApiException(
    val service: String,
    val reason: String,
) : RuntimeException("$service API 호출 실패: $reason")
