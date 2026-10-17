package com.musicsearch.back.domain.curation

/** 위경도가 범위를 벗어났거나 숫자가 아님 (WTR-006). API 계층에서 400으로 응답한다 */
class InvalidCoordinateException(
    val field: String,
    val value: Double,
) : RuntimeException("$field 값이 유효 범위를 벗어났습니다: $value")
