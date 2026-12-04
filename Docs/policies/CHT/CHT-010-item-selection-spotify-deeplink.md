# [CHT-010] 차트 항목 탭 시 Spotify 딥링크 연동

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 차트 인터랙터 (`ChartInteractor`, `SpotifyAppService`) | `Features/Chart/Feature` | 2026-12-03 |

---

## 1. 정책 개요
차트에서 관심 있는 트랙이나 아티스트를 탭했을 때 **Spotify 앱 딥링크를 우선 호출하고, 앱 미설치 시 웹 브라우저 검색으로 자동 폴백**합니다.

---

## 2. 상세 규칙 및 기준
| 우선순위 | 연동 방식 | 링크 포맷 및 파라미터 |
| :---: | :--- | :--- |
| **1차 (Primary)** | **Spotify 앱 딥링크 / Web URL** | `external_urls.spotify` (공식 URI/URL) |
| **2차 (Fallback)** | **Spotify 웹 검색 Fallback** | `https://open.spotify.com/search/{encodedQuery}` |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 아이템 탭 시 단말에 Spotify 앱이 설치되어 있으면 즉시 앱이 열리며 해당 곡/아티스트 페이지로 점프합니다.
- 미설치 단말인 경우 사파리 웹 브라우저가 열리며 검색 결과가 노출됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 날씨·디깅 추천 곡의 링크는 서버가 사용자가 고른 앱 기준으로 만든다([SET-002](../SET/SET-002-music-app-selection.md), [WTR-011](../WTR/WTR-011-spotify-metadata-enrichment.md)). 차트는 iOS가 Spotify를 직접 호출하므로 BFF 이관 때 같은 규칙으로 바꾼다.
- **연관 정책 / 안건**:
- [SET-001: Spotify 계정 연동](../SET/SET-001-spotify-account-connection.md)
- [COM-004: Spotify 토큰 갱신 및 Fallback](../COM/COM-004-spotify-token-refresh-and-fallback.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:89-110, 213-229; MusicSearch/Core/Infrastructure/Spotify/SpotifyAppService.swift:40-59`
- 서버 추천 곡(날씨·디깅): `MusicSearch/Core/Domain/UseCases/FetchTrackDeepLinkUseCase.swift` (서버가 준 `link`가 있으면 그대로 열고, 없으면 위 Spotify 규칙)

### 주요 값 및 원문 표현식
- `1차: external_urls.spotify / 2차 폴백: https://open.spotify.com/search/{encodedQuery}`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-27 고른 음악 앱 기준 링크(SET-002)와의 관계 명시 (차트 규칙 변경 없음)`
- `2026-10-27 서버 추천 곡은 link 우선 근거 코드 추가 (차트 규칙 변경 없음)`
</details>
