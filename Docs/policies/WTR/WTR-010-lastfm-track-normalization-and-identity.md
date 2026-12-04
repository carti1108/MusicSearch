# [WTR-010] 추천 곡 식별자 규칙

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 추천 카탈로그 곡 식별자와 같은 곡 판정 (`TrackKey`, `CatalogTrack`, 카탈로그 수집) | `Back` (`:domain`) | 2026-12-03 |

---

## 1. 정책 개요
추천 결과 곡(날씨·디깅)의 **식별자와 같은 곡 판정 기준**입니다. 같은 곡은 요청마다, 출처가 달라도 같은 `id`를 받습니다. 요청마다 임의 UUID가 발급되어 같은 곡이 중복 표시되던 문제([OQ-SRC-003](../open-questions.md))를 추천 경로에서 막습니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **곡 식별자(`id`)** | ISRC가 있으면 **`isrc:{ISRC}`**, 없으면 **`key:{정규화 곡명}\|{정규화 아티스트}`**. 임의 UUID 사용 금지 |
| **같은 곡 판정** | ISRC가 같으면 같은 곡, ISRC가 없으면 정규화 키가 같으면 같은 곡. 합칠 때는 비어 있는 ISRC·장르를 서로 채움 |
| **정규화 키** | 소문자 → `(...)`·`[...]` 제거 → ` - ` 이후 제거 → `feat.`/`ft.`/`featuring` 이후 제거 → 영문자·숫자·한글 외 문자를 공백으로 → 공백 압축·앞뒤 제거. 예: `Get Lucky (feat. Pharrell Williams)`, `Get Lucky - Remastered 2013`, ` get  lucky ` 는 같은 키 |
| **제외 대상** | 곡명 또는 아티스트가 비어 있는 곡은 카탈로그에 넣지 않음 |
| **결과 곡 수** | 최대 20곡, 20곡 이하 허용 ([REC-001-D](../REC/REC-001-recommendation-engine.md)) |
| **0곡** | **실패로 취급**하여 [WTR-007](./WTR-007-error-handling-no-fallback-curation.md)에 따라 에러 응답, **캐시하지 않음** |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 같은 곡은 요청할 때마다 같은 `id`를 받아, 목록과 보관함에서 중복 판별이 안정적입니다.
- 앱은 `id`를 문자열로만 다루므로 형식이 바뀌어도 동작에 영향이 없습니다.

---

## 4. 예외 및 연관 정책
- **연관 정책 / 안건**:
- [REC-001: 자체 추천 엔진](../REC/REC-001-recommendation-engine.md)
- [WTR-005: BFF 단일 엔드포인트 수신](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [WTR-006: 서버 Redis 캐시 (디깅 캐시 키도 정규화 키 사용)](./WTR-006-cache-policy-and-no-auto-refresh.md)
- [WTR-007: 에러 시 대체 큐레이션 부재](./WTR-007-error-handling-no-fallback-curation.md)
- [OQ-SRC-003: UUID 발급으로 인한 중복 트랙 노출](../open-questions.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `Back/domain/.../recommendation/TrackKey.kt` (정규화 키), `CatalogTrack.kt`, `Back/domain/.../catalog/ImportCatalogUseCase.kt`·`RefreshCatalogUseCase.kt` (id 부여, 병합)

### 주요 값 및 원문 표현식
- `id: isrc:{ISRC} 우선, 없으면 key:{곡명}|{아티스트} / 곡 수 상한 20`

### 검증 방법
- domain `TrackKeyTests`: feat·괄호·리마스터·대소문자·공백 무시, 한글 유지 / `RefreshCatalogUseCaseTests`·`ImportCatalogUseCaseTests`: ISRC 병합, 정규화 키 병합

### 비고
- `파일명은 기존 링크 보존을 위해 유지`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-16 BFF 외부 API 연동(Phase 3-3) 정책 보강으로 신설`
- `2026-10-17 적용 범위를 ADR-0002 구조(어댑터, :infrastructure)로 갱신`
- `2026-10-17 BFF 구현 반영 (결정적 해시는 이름 기반 UUID로 구현, 근거 코드와 검증 테스트 기입)`
- `2026-10-25 Last.fm 곡 정제 → 추천 카탈로그 식별자 규칙으로 개정 (ISRC 우선 id, 정규화 키, Last.fm 이미지 규칙 삭제, REC-001, ADR-0010, #14)`
- `2026-10-26 #14 전환 완료 (근거 코드 기입, 전환 후 적용 비고 삭제)`
</details>
