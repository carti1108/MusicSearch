package com.musicsearch.back.domain.common

/**
 * 외부 데이터 소스(날씨, 곡 데이터 등)를 사용할 수 없음 (WTR-007, COM-006).
 *
 * 어댑터가 HTTP 클라이언트 예외 등을 이 도메인 에러로 변환한다 (ADR-0002).
 * 원인 예외(cause)와 요청 URL은 의도적으로 담지 않는다.
 * 일부 외부 API는 키를 URL 쿼리로 받아, 원인 예외 메시지에 키가 그대로 노출되기 때문이다 (COM-005).
 *
 * @property kind 어떤 종류의 데이터인지. API 계층이 에러 코드를 고를 때 쓴다 (COM-008)
 * @property source 어댑터 이름 (로그용). API 계층은 이 값을 보지 않는다
 * @property reason 실패 이유 (로그용). 응답 본문에는 넣지 않는다
 */
class SourceUnavailableException(
    val kind: SourceKind,
    val source: String,
    val reason: String,
) : RuntimeException("$source 소스 사용 불가: $reason")
