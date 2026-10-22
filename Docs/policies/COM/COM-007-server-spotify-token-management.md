# [COM-007] 서버 Spotify 앱 토큰 관리

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | BFF Spotify 토큰 관리 (`SpotifyTokenProvider`) | `MusicSearch-Back` (`:infrastructure`) | 2026-10-17 |

---

## 1. 정책 개요
BFF가 Spotify **Client Credentials 토큰**을 발급·보관·갱신하는 규칙입니다. iOS 앱의 토큰 정책([COM-004](./COM-004-spotify-token-refresh-and-fallback.md))과는 별개이며, 날씨 추천의 메타데이터 보강([WTR-011](../WTR/WTR-011-spotify-metadata-enrichment.md))에 사용합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **발급 방식** | Client Credentials (`POST /api/token`, Basic 인증) |
| **보관 위치** | 서버 메모리. 디스크, Redis, 로그에 저장하지 않음 |
| **갱신 시점** | 만료 **60초 전**부터 새로 발급 (`expires_in - 60초`) |
| **동시 갱신** | 갱신이 필요한 요청이 여럿이어도 **발급 요청은 1회만** 보내고, 나머지는 그 결과를 기다림 |
| **401 응답** | 보관 토큰을 버리고 **1회 재발급 후 원래 요청을 1회 재시도**. 재시도도 실패하면 실패 처리 |
| **발급 실패** | 해당 보강을 실패로 처리 ([WTR-011](../WTR/WTR-011-spotify-metadata-enrichment.md)에 따라 원본 유지) |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자는 토큰을 의식하지 않으며, 토큰은 약 1시간에 한 번 재발급됩니다.
- 여러 곡을 동시에 보강하는 중에 토큰이 만료되어도 재발급 요청은 한 번만 나갑니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 401 재시도는 [COM-006](./COM-006-external-api-timeout-and-retry.md) "재시도 없음"의 유일한 예외입니다.
- **연관 정책 / 안건**:
- [COM-004: Spotify 자격증명 토큰 자동 갱신 및 웹 Fallback (iOS)](./COM-004-spotify-token-refresh-and-fallback.md)
- [COM-005: 외부 API 자격증명 서버 은닉](./COM-005-external-api-credential-hiding.md)
- [COM-006: 외부 API 호출 타임아웃 및 재시도 표준](./COM-006-external-api-timeout-and-retry.md)
- [WTR-011: Spotify 메타데이터 보강 규칙](../WTR/WTR-011-spotify-metadata-enrichment.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF: `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/spotify/SpotifyTokenProvider.kt` (메모리 보관, 잠금 + 이중 확인으로 동시 발급 1회, 거절된 토큰만 폐기), `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/spotify/SpotifyMetadataEnricher.kt` (401 시 1회 재발급 후 재시도)
- 규칙의 출처 (iOS): `MusicSearch/Core/Infrastructure/Spotify/SpotifyAuthServiceImpl.swift (getClientCredentialsToken: Mutex<Task?>, expires_in - 60)`, `MusicSearch/Core/Infrastructure/Spotify/SpotifyAPI.swift (tokenRefreshLeeway = 60)`

### 주요 값 및 원문 표현식
- `갱신 여유 60초, 401 시 재발급 1회 + 재시도 1회, 토큰 보관은 메모리`

### 검증 방법
- `infrastructure SpotifyTokenProviderTests: Basic 인증과 client_credentials 발급, 만료 60초 전까지 재사용, 60초 전 재발급, 동시 8개 요청에 발급 1회, 거절된 토큰과 같을 때만 폐기, 발급 실패 시 시크릿 미노출`
- `infrastructure SpotifyMetadataEnricherTests: 401 시 토큰 폐기 후 1회 재시도, 재시도도 401이면 원본 유지`

### 비고
- `서버가 여러 대가 되면 인스턴스마다 토큰을 따로 가진다 (현재 1대). Client Credentials 토큰은 사용자 정보가 없어 인스턴스 간 공유가 필수는 아님`
- `Basic 인증 헤더에는 Client Secret이 base64로 들어가며 base64는 암호화가 아니므로 헤더를 로그에 남기지 않는다 (COM-005)`

### 변경 이력
- `2026-10-17 BFF 외부 API 연동(Phase 3-4) 정책 보강으로 신설`
- `2026-10-17 BFF 구현 반영 (SpotifyTokenProvider 근거 코드와 검증 테스트 기입)`
</details>
