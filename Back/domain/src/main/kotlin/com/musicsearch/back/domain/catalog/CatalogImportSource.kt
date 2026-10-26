package com.musicsearch.back.domain.catalog

/**
 * 원본 데이터의 발매 하나 (REC-001 3절, ADR-0011). 덤프 형식(Discogs XML 등)과 무관한 모양이다.
 *
 * @property artists 발매 아티스트. 원본 고유의 표기(동명이인 구분 접미어 등)는 어댑터가 지운다
 * @property genres 원본의 장르·스타일 이름 그대로 (소문자 변환은 가져오기 유스케이스가 한다)
 * @property releaseDate `yyyy`, `yyyy-MM`, `yyyy-MM-dd` 중 하나. 모르면 null
 */
data class SourceRelease(
    val artists: List<String>,
    val genres: Set<String>,
    val releaseDate: String?,
    val tracks: List<SourceTrack>,
)

/** @property artists 트랙별 아티스트(컴필레이션 등). 비어 있으면 발매 아티스트를 쓴다 */
data class SourceTrack(
    val title: String,
    val artists: List<String> = emptyList(),
)

/**
 * 카탈로그 가져오기 원본 포트 (ADR-0011). 1차 구현은 Discogs 덤프 XML 리더.
 * 원본이 크므로 목록이 아니라 하나씩 흘려보낸다.
 */
interface CatalogImportSource {
    /** @param limit 앞에서부터 읽을 발매 수(빠른 확인 모드). null이면 끝까지 */
    fun forEachRelease(limit: Int?, action: (SourceRelease) -> Unit)
}
