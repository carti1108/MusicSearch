# [COM-005] 외부 API 자격증명 서버 은닉

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | BFF 설정 및 외부 API 어댑터 (`application.yml`, `ExternalApiProperties`) | `MusicSearch-Back` (`:app`, `:infrastructure`) | 2026-10-17 |

---

## 1. 정책 개요
Spotify Client Secret, OpenWeatherMap API Key, Last.fm API Key를 **BFF 서버의 환경변수로만 보관**하여, 앱 바이너리 분석이나 소스 유출로 인한 자격증명 노출을 차단하는 보안 정책입니다.

---

## 2. 상세 규칙 및 기준
| 대상 자격증명 | 보관 위치 | 금지 사항 |
| :--- | :--- | :--- |
| **Spotify Client ID / Secret** | 서버 환경변수 | iOS 번들, 응답 본문, 로그, Git 저장소 포함 금지 |
| **OpenWeatherMap API Key** | 서버 환경변수 | 위와 동일 |
| **Last.fm API Key** | 서버 환경변수 | 위와 동일 |

| 운영 규칙 | 규격 |
| :--- | :--- |
| **설정 주입 방식** | `application.yml`은 `${환경변수명}` 참조만 허용하고 실제 값은 기재하지 않음 |
| **로컬 시크릿 파일** | `.env` 등 실제 값을 담은 파일은 `.gitignore` 대상 |
| **로그 출력** | 외부 API 호출 로그의 키/토큰 값은 마스킹 |
| **Spotify 토큰** | 서버가 Client Credentials 토큰을 발급·메모리 캐싱·만료 시 자동 갱신 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자와 iOS 앱은 외부 API 키를 알 필요가 없으며, **위경도만 BFF에 전달**합니다.
- 키가 노출되더라도 서버 환경변수만 교체하면 되고 앱 재배포가 필요하지 않습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항 (미이관 경로)**: 트랙 검색(SRC)·차트(CHT)·디깅(DIG) 등 BFF로 이관되지 않은 경로는 iOS가 Last.fm과 Spotify를 직접 호출하므로, 이관 전까지 `LASTFM_API_KEY`와 `SPOTIFY_CLIENT_*` 자격증명이 클라이언트에 잔존합니다. 날씨 추천에서만 쓰이던 `OPENWEATHERMAP_API_KEY`는 iOS 연동이 끝나 앱 Info.plist 주입에서 제거되었습니다. 본 정책은 **날씨 추천(BFF 큐레이션) 경로**부터 적용됩니다.
- **연관 정책 / 안건**:
- [COM-004: Spotify 토큰 자동 갱신 및 웹 Fallback](./COM-004-spotify-token-refresh-and-fallback.md)
- [WTR-005: BFF 단일 엔드포인트 수신](../WTR/WTR-005-track-fetch-and-metadata-enrichment.md)
- [ADR-0001: BFF 서버 및 Redis 캐시 계층 채택](../../adr/ADR-0001-bff-and-redis-cache.md)
- [OQ-COM-001: 클라이언트 잔존 자격증명](../open-questions.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `app/src/main/resources/application.yml` (`.env` import, `${환경변수}` 참조만 사용)
- `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/config/ExternalApiProperties.kt` (`@NotBlank` 시작 시 검증, 로그 노출 방지를 위해 data class 미사용)
- `.gitignore` (`.env` 제외), `.env.example` (이름만 있는 견본)

### 주요 값 및 원문 표현식
- `환경변수 주입(${...}), .env는 .gitignore, 로그 키 마스킹`

### 검증 방법
- `Phase 3 설정 리뷰: application.yml 및 저장소에 실제 키 값이 포함되지 않았는지 확인`
- `응답 본문 및 로그에 키가 노출되지 않는지 확인`

### 비고
- `COM-004의 날씨 추천 경로 토큰 발급 책임은 클라이언트에서 서버로 이동`

### 변경 이력
- `2026-10-16 BFF 도입에 따른 신설`
- `2026-10-17 구현 근거 코드 기입 (ADR-0002 구조 반영)`
- `2026-10-18 미이관 경로의 범위를 정정 (Spotify뿐 아니라 Last.fm 키도 검색·차트·디깅이 쓰므로 앱에 잔존)`
- `2026-10-18 iOS 날씨 경로 BFF 연동 반영 (앱의 OPENWEATHERMAP_API_KEY 주입 제거)`
</details>
