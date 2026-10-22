# [COM-006] 외부 API 호출 타임아웃 및 재시도 표준

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | BFF 외부 API 클라이언트 (OpenWeatherMap, Last.fm, Spotify) | `MusicSearch-Back` | 2026-10-16 |

---

## 1. 정책 개요
외부 API가 느리거나 응답하지 않을 때 서버가 무한정 대기하지 않도록 **타임아웃을 제한**하고, 호출 한도(Rate Limit) 소모와 응답 지연 증폭을 막기 위해 **재시도를 하지 않는** 표준입니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 값 |
| :--- | :--- |
| 연결 타임아웃 | **2초** |
| 응답 대기 타임아웃 | **3초** |
| 재시도 | **없음 (0회)** |
| 실패 판정 | 타임아웃, 연결 실패, 4xx 응답(429 포함), 5xx 응답, **HTTP 200이지만 응답 본문이 에러인 경우** (예: Last.fm `error` 필드) |
| 실패 시 동작 | 대체 추천 없이 [WTR-007](../WTR/WTR-007-error-handling-no-fallback-curation.md)에 따라 표준 에러 응답 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 외부 API 장애 시 사용자는 최대 약 5초 안에 에러 안내를 받습니다.
- 실패 로그에는 키와 토큰 값을 마스킹합니다. ([COM-005](./COM-005-external-api-credential-hiding.md))

---

## 4. 예외 및 연관 정책
- **예외 사항**: 곡 단위 Spotify 메타데이터 보강 실패는 전체 실패가 아니라 Last.fm 원본 정보를 유지합니다. ([WTR-005](../WTR/WTR-005-track-fetch-and-metadata-enrichment.md))
- **예외 사항**: Spotify 401 응답은 [COM-007](./COM-007-server-spotify-token-management.md)에 따라 토큰을 재발급한 뒤 1회 재시도합니다. (재시도 없음 원칙의 유일한 예외)
- **예외 사항**: Spotify 보강 단계 전체에는 [WTR-011](../WTR/WTR-011-spotify-metadata-enrichment.md)의 3초 상한이 추가로 적용됩니다.
- **연관 정책 / 안건**:
- [WTR-007: 에러 발생 시 대체 추천 부재](../WTR/WTR-007-error-handling-no-fallback-curation.md)
- [COM-005: 외부 API 자격증명 서버 은닉](./COM-005-external-api-credential-hiding.md)
- [COM-007: 서버 Spotify 앱 토큰 관리](./COM-007-server-spotify-token-management.md)
- [ADR-0001: BFF 서버 및 Redis 캐시 계층 채택](../../adr/ADR-0001-bff-and-redis-cache.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `app/src/main/resources/application.yml` (`spring.http.client.connect-timeout: 2s`, `read-timeout: 3s`, 모든 RestClient에 공통 적용)
- `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/weather/OpenWeatherMapWeatherRepository.kt` (실패를 도메인 에러 `SourceUnavailableException`으로 변환)

### 주요 값 및 원문 표현식
- `연결 2초, 응답 대기 3초, 재시도 0회`

### 검증 방법
- `app WeatherRepositoryTimeoutTests: 5초 지연 서버 호출 시 약 3초에 도메인 에러로 실패`

### 비고
- `재시도, 서킷 브레이커 등은 현재 범위에서 제외 (필요해지면 정책 개정으로 도입)`
- `OQ-WTR-005 (대체 큐레이션 제공 검토)와 연계하여 향후 폴백 정책을 재검토`

### 변경 이력
- `2026-10-16 외부 API 연동(Phase 3) 정책 보강으로 신설`
- `2026-10-16 실패 판정에 "HTTP 200 + 에러 본문" 추가 (Last.fm 대응)`
- `2026-10-17 구현 근거 코드와 검증 테스트 기입 (ADR-0002 구조 반영)`
- `2026-10-17 예외 추가: Spotify 401 재발급 1회 재시도(COM-007), 보강 단계 3초 상한(WTR-011)`
</details>
