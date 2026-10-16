# [WTR-010] Last.fm 수신 곡 정제 및 식별자 규칙

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | BFF Last.fm 어댑터 및 곡 정제 (`LastFmTrackRecommender`, `LastFmTrackNormalizer`) | `MusicSearch-Back` (`:infrastructure`) | 2026-10-17 |

---

## 1. 정책 개요
Last.fm에서 받은 태그별 인기곡을 앱에 내려주기 전에 **식별자 부여, 무효 곡 제거, 중복 제거, 이미지 정리**를 서버가 수행하는 규칙입니다. 요청마다 달라지는 임의 UUID 때문에 같은 곡이 중복 표시되던 문제([OQ-SRC-003](../open-questions.md))를 날씨 추천 경로에서 해소합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **곡 식별자(`id`)** | `mbid`가 있으면 `mbid`, 없으면 소문자 변환·앞뒤 공백 제거한 `"가수\|제목"`의 **결정적 해시**. 임의 UUID 사용 금지 |
| **제외 대상** | 제목 또는 가수가 비어 있는 곡 |
| **중복 제거** | 같은 `"가수\|제목"`은 **첫 번째만 유지**(순서 보존). 개수를 20곡으로 다시 채우지 않으며 **20곡 이하**를 허용 |
| **이미지** | **Spotify 보강 값을 우선** 사용. Last.fm 이미지는 Spotify 보강 실패 시 폴백이며, `extralarge` 우선 / 없으면 비어있지 않은 첫 값 / 더미 해시(`2a96cbd8b46e442fc41c2b86b821562f`) 포함 시 제외 / `http`는 `https`로 변환 |
| **정제 후 0곡** | **실패로 취급**하여 [WTR-007](./WTR-007-error-handling-no-fallback-curation.md)에 따라 에러 응답, **캐시하지 않음** |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 같은 곡은 요청할 때마다 같은 `id`를 받아, 목록과 보관함에서 중복 판별이 안정적입니다.
- Last.fm 곡 이미지는 대부분 더미 별 이미지라서 실제 앨범 아트는 Spotify 보강에서 채워집니다.
- 정제 결과가 20곡보다 적어도 그대로 응답하며, 앱은 받은 곡만 표시합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: Last.fm이 HTTP 200으로 에러 본문을 내려주는 경우는 [COM-006](../COM/COM-006-external-api-timeout-and-retry.md)의 실패 판정을 따릅니다.
- **연관 정책 / 안건**:
- [WTR-005: BFF 단일 엔드포인트 수신](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [WTR-006: 서버 Redis 캐시 및 GPS 격자화](./WTR-006-cache-policy-and-no-auto-refresh.md)
- [WTR-007: 에러 시 대체 큐레이션 부재](./WTR-007-error-handling-no-fallback-curation.md)
- [SRC-007: Last.fm 더미 이미지 필터 (검색 경로)](../SRC/SRC-007-lastfm-pagination-dummy-filter.md)
- [OQ-SRC-003: UUID 발급으로 인한 중복 트랙 노출](../open-questions.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF: `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/lastfm/LastFmTrackNormalizer.kt` (식별자, 제외, 중복, 이미지), `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/lastfm/LastFmTrackRecommender.kt` (0곡 실패, HTTP 200 에러 본문 처리)
- 규칙의 출처 (iOS): `MusicSearch/Core/Infrastructure/LastFM/DTOs/TrackDTO.swift (LastFMTrackTagDTO.toDomain)`, `MusicSearch/Core/Infrastructure/LastFM/DTOs/LastFMURL.swift`

### 주요 값 및 원문 표현식
- `id: mbid 우선, 없으면 "가수|제목" 정규화 키의 이름 기반 UUID(UUID.nameUUIDFromBytes) / 더미 해시 2a96cbd8b46e442fc41c2b86b821562f / 곡 수 상한 20`

### 검증 방법
- `infrastructure LastFmTrackNormalizerTests: id 결정성(대소문자·공백 무관), 빈 제목·가수 제외, 중복 제거 순서 보존, 이미지 규칙`
- `infrastructure LastFmTrackRecommenderTests: 0곡 시 실패, HTTP 200 에러 본문 실패, 1곡 객체 응답, limit 적용`

### 비고
- `iOS 기존 코드는 mbid가 없으면 매번 UUID를 발급하여 요청마다 id가 달라짐 (OQ-SRC-003). 본 정책은 날씨 추천 경로에 한해 이를 해소하며 검색 경로는 별도 개정 필요`
- `Last.fm 곡 이미지는 대부분 더미라 Spotify 값을 우선 (사용자 확인)`

### 변경 이력
- `2026-10-16 BFF 외부 API 연동(Phase 3-3) 정책 보강으로 신설`
- `2026-10-17 적용 범위를 ADR-0002 구조(어댑터, :infrastructure)로 갱신`
- `2026-10-17 BFF 구현 반영 (결정적 해시는 이름 기반 UUID로 구현, 근거 코드와 검증 테스트 기입)`
</details>
