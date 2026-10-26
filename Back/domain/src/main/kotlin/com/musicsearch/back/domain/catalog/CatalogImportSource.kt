package com.musicsearch.back.domain.catalog

/**
 * 원본 데이터의 발매 하나 (REC-001 3절, ADR-0011). 덤프 형식(Discogs XML 등)과 무관한 모양이다.
 *
 * @property artists 발매 아티스트
 * @property genres 원본의 장르·스타일 이름 그대로 (소문자 변환은 가져오기 유스케이스가 한다)
 * @property releaseDate `yyyy`, `yyyy-MM`, `yyyy-MM-dd` 중 하나. 모르면 null
 * @property official 공식 발매인지 (부틀렉이면 false)
 * @property videoOnly 영상 매체(DVD·Blu-ray·VHS 등)만 든 발매인지
 * @property nonMusic 인터뷰·스포큰 워드·코미디·콘서트 영상 같은 비음악 발매인지
 * @property nonRetail 시험·홍보용 음반(테스트 프레싱, 화이트 라벨)인지
 * @property grouped 여러 판본이 묶인 정식 음반 묶음(Discogs master)에 속한 발매인지. 정식 유통의 신호다
 *
 * 원본 고유 단어(Discogs 형식명·장르명)로 위 값을 정하는 일은 어댑터가 한다.
 */
data class SourceRelease(
    val artists: List<SourceArtist>,
    val genres: Set<String>,
    val releaseDate: String?,
    val tracks: List<SourceTrack>,
    val official: Boolean = true,
    val videoOnly: Boolean = false,
    val nonMusic: Boolean = false,
    val nonRetail: Boolean = false,
    val grouped: Boolean = false,
)

/** @property artists 트랙별 아티스트(컴필레이션 등). 비어 있으면 발매 아티스트를 쓴다 */
data class SourceTrack(
    val title: String,
    val artists: List<SourceArtist> = emptyList(),
)

/**
 * 원본의 아티스트.
 *
 * @property name 표시·저장할 이름 (원본의 구분 번호·표기 기호는 어댑터가 지운다)
 * @property variant 이름이 같은 다른 아티스트를 가르는 원본의 구분 값(Discogs의 `Dave (69)`이면 `69`). 없으면 null
 */
data class SourceArtist(
    val name: String,
    val variant: String? = null,
)

/**
 * 카탈로그 가져오기 원본 포트 (ADR-0011). 1차 구현은 Discogs 덤프 XML 리더.
 * 원본이 크므로 목록이 아니라 하나씩 흘려보낸다.
 */
interface CatalogImportSource {
    /** @param limit 앞에서부터 읽을 발매 수(빠른 확인 모드). null이면 끝까지 */
    fun forEachRelease(limit: Int?, action: (SourceRelease) -> Unit)
}
