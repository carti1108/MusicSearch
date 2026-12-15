package com.musicsearch.back.domain.common

/**
 * 어떤 종류의 데이터를 가져오지 못했는지 (COM-008).
 * 어댑터 이름(카탈로그, iTunes 등)이 아니라 도메인 개념이라, 추천 소스가 바뀌어도 API 계층은 바뀌지 않는다 (ADR-0002).
 */
enum class SourceKind {
    /** 추천 곡 목록 */
    TRACKS,

    /** 곡 메타데이터 보강 (실패해도 전체 응답은 성공이라 API로 나가지 않는다, WTR-011) */
    METADATA,

    /** 앱의 곡·앨범 검색 (ARC-010, ADR-0025) */
    SEARCH,
}
