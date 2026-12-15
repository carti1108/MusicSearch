# [COM-008] BFF API 에러 응답 규격

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | BFF API 에러 응답 (`ApiExceptionHandler`) | `MusicSearch-Back` (`:api`) | 2026-12-15 |

---

## 1. 정책 개요
BFF의 모든 API는 실패할 때 **같은 모양의 본문**으로 응답합니다. 앱은 HTTP 상태 코드가 아니라 본문의 `code`로 분기합니다.

---

## 2. 상세 규칙 및 기준
본문 형식 (`Content-Type: application/json`)
```json
{ "code": "TRACKS_UNAVAILABLE", "message": "추천 곡을 불러오지 못했습니다." }
```

| `code` | HTTP | 언제 | 기본 `message` |
| :--- | :---: | :--- | :--- |
| `INVALID_REQUEST` | 400 | 디깅 `title`·`artist` 누락, 공백, 200자 초과. `app`이 목록에 없는 값. 장르 제안 `title`·`artist` 누락·공백·200자 초과, 요청 본문 JSON 형식 오류 검색 `q` 누락·공백·200자 초과, `market`이 두 글자 영문이 아님, 앨범 ID가 영문·숫자가 아님 (ARC-010). | 요청 형식이 올바르지 않습니다. |
| ~~`INVALID_COORDINATE`~~ | 400 | **폐기 (2026-12-04, 날씨 API 제거)**. 위경도 범위 밖, NaN·무한대 ([WTR-006](../WTR/WTR-006-cache-policy-and-no-auto-refresh.md)) | 위치 정보가 올바르지 않습니다. |
| `NOT_FOUND` | 404 | 없는 경로, 지원하지 않는 HTTP 메서드 | 요청한 기능을 찾을 수 없습니다. |
| ~~`GENRE_NOT_FOUND`~~ | 404 | **폐기 (2026-12-15, 크레이트 API 삭제)**. 크레이트 `genreId`가 장르 사전에 없음 ([REC-001-D](../REC/REC-001-recommendation-engine.md)) | 요청한 장르를 찾을 수 없습니다. |
| ~~`WEATHER_UNAVAILABLE`~~ | 502 | **폐기 (2026-12-04, 날씨 API 제거)**. 날씨 조회 실패 ([COM-006](./COM-006-external-api-timeout-and-retry.md)) | 날씨 정보를 불러오지 못했습니다. |
| `TRACKS_UNAVAILABLE` | 502 | 추천할 곡 없음: 카탈로그 비어 있음, 맞는 곡 0곡, 디깅 시드 장르를 못 찾음, 장르 맵 활성 세부장르 0건 ([REC-001](../REC/REC-001-recommendation-engine.md)) | 추천 곡을 불러오지 못했습니다. |
| `SEARCH_UNAVAILABLE` | 502 | 앱의 곡·앨범 검색 출처(Spotify) 호출 실패: 응답 오류, 토큰 재발급 후에도 거절, 연결 실패 ([ARC-010](../ARC/ARC-010-search-debounce-and-query-limits.md), ADR-0025) | 검색 결과를 불러오지 못했습니다. |
| `INTERNAL_ERROR` | 500 | 그 외 예상하지 못한 오류 | 일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요. |

| 규칙 | 내용 |
| :--- | :--- |
| **내부 정보 미노출** | 외부 API의 상태 코드, 예외 메시지, 스택 트레이스, 키·토큰은 본문에 넣지 않고 서버 로그에만 남긴다 ([COM-005](./COM-005-external-api-credential-hiding.md)) |
| **문구** | `message`는 사용자에게 그대로 보여 줄 수 있는 한국어 기본 문구. 앱은 `code`로 동작(재시도 버튼 등)을 정하고 문구를 덮어쓸 수 있다 |
| **코드 추가** | 새 `code`는 이 정책을 개정해서 추가한다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 502·500은 재시도로 해결될 수 있는 오류이고, 400은 요청을 바꿔야 하는 오류입니다.
- 이미지·링크 보강 실패는 에러가 아니므로 이 규격에 나오지 않습니다 ([WTR-011](../WTR/WTR-011-spotify-metadata-enrichment.md)).

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [WTR-005: BFF 단일 엔드포인트 수신](../WTR/WTR-005-track-fetch-and-metadata-enrichment.md)
- [WTR-006: 서버 Redis 캐시 및 GPS 격자화](../WTR/WTR-006-cache-policy-and-no-auto-refresh.md)
- [WTR-007: 에러 시 사용자 안내 및 대체 추천 부재](../WTR/WTR-007-error-handling-no-fallback-curation.md)
- [COM-002: 전역 에러 알럿 표준 (iOS)](./COM-002-global-error-presentation-standard.md)
- [COM-005: 외부 API 자격증명 서버 은닉](./COM-005-external-api-credential-hiding.md)
- [COM-006: 외부 API 호출 타임아웃 및 재시도 표준](./COM-006-external-api-timeout-and-retry.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF: `api/src/main/kotlin/com/musicsearch/back/api/error/ApiExceptionHandler.kt` (`@RestControllerAdvice`, 코드 표 `ApiError`), `domain/src/main/kotlin/com/musicsearch/back/domain/common/SourceUnavailableException.kt` (종류 `kind`), `domain/src/main/kotlin/com/musicsearch/back/domain/common/SourceKind.kt`
- 클라이언트: `Shared/Core/Domain/Common/Sources/Errors/BackendError.swift`, `Shared/Core/Infrastructure/Backend/Sources/BackendClient.swift` (본문 `code`로 분기, #40)

### 주요 값 및 원문 표현식
- `본문 {code, message}, 400 INVALID_REQUEST, 404 NOT_FOUND, 502 TRACKS_UNAVAILABLE, 502 SEARCH_UNAVAILABLE, 500 INTERNAL_ERROR`

### 검증 방법
- `api SimilarTracksApiTests·GenreMapApiTests: 코드별 상태 코드와 본문`
- `app ApiWiringTests: 전체 컨텍스트에서 없는 경로와 누락 파라미터가 COM-008 본문으로 응답`
- `실제 서버 호출로 400(누락, 숫자 아님, 범위 밖, NaN), 404(없는 경로, POST) 확인`
- `Shared BackendClientTests: 오류 본문 code별 BackendError 분기, code를 못 읽을 때 5xx는 internalError`

### 비고
- `외부 장애의 구분은 도메인 에러의 종류(kind)로 판단한다 (TRACKS -> TRACKS_UNAVAILABLE, SEARCH -> SEARCH_UNAVAILABLE). 어댑터 이름(catalog 등)이 아니라 도메인 개념이라 추천 소스가 바뀌어도 API 계층은 바뀌지 않는다 (ADR-0002)`
- `그 외 종류(METADATA 등)나 예상하지 못한 예외는 INTERNAL_ERROR로 응답한다`
- `요청 추적용 ID(requestId) 같은 필드는 현재 범위에서 제외`

### 변경 이력
- `2026-12-15 크레이트 API 삭제로 GENRE_NOT_FOUND 폐기, INVALID_REQUEST·TRACKS_UNAVAILABLE에서 크레이트 항목 제외`
- `2026-12-15 SEARCH_UNAVAILABLE(502) 추가: 앱 곡·앨범 검색(Spotify) 실패, INVALID_REQUEST에 검색어 공백·200자 초과·잘못된 지역·앨범 ID 형식 (ADR-0025)`
- `2026-12-04 클라이언트 구현 근거 코드 추가: Shared BackendAPIClient (#40)`
- `2026-12-04 INVALID_REQUEST에 장르 제안 title·artist 누락·공백·200자 초과와 본문 JSON 형식 오류 추가 (#26)`
- `2026-12-04 크레이트 API: GENRE_NOT_FOUND(404) 추가, INVALID_REQUEST에 genreId 공백·100자 초과, TRACKS_UNAVAILABLE에 크레이트 0곡 추가 (#25)`
- `2026-12-04 날씨 API 제거로 INVALID_COORDINATE·WEATHER_UNAVAILABLE 폐기, INVALID_REQUEST에서 lat·lon 제외, TRACKS_UNAVAILABLE에 장르 맵 0건 추가 (#23, ADR-0014)`
- `2026-10-17 BFF API(Phase 5) 정책 보강으로 신설`
- `2026-10-17 지원하지 않는 HTTP 메서드를 NOT_FOUND에 포함, 장애 구분 기준을 도메인 에러 종류(kind)로 명시`
- `2026-10-17 BFF 구현 반영 (근거 코드와 검증 테스트 기입)`
- `2026-10-26 INVALID_REQUEST에 디깅 시드 누락·공백·200자 초과, TRACKS_UNAVAILABLE을 자체 추천 엔진 기준(카탈로그 비어 있음, 0곡, 시드 장르 없음)으로 (REC-001, #14)`
- `2026-10-27 INVALID_REQUEST에 모르는 app 값 추가 (SET-002)`
</details>
