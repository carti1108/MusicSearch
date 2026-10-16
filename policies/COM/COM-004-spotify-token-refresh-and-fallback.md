# [COM-004] Spotify 자격증명 토큰 자동 갱신 및 웹 Fallback

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | Spotify 인프라 서비스 (`SpotifyAppService`) | `Core/Infrastructure/Spotify` | 2026-10-15 |

---

## 1. 정책 개요
Spotify API 통신 시 토큰 만료 에러를 자동 치유하기 위한 **Client Credentials 자동 재발급 및 딥링크 실패 시 웹 검색 URL 폴백 규칙**입니다.

---

## 2. 상세 규칙 및 기준
| 상황 | 복구 동작 | Fallback URL 규격 |
| :--- | :--- | :--- |
| **토큰 만료 / 미보유** | Client Credentials 방식으로 백그라운드 자동 재발급 후 원래 요청 재시도 | - |
| **딥링크 URL 생성 실패** | Spotify 공식 웹 검색 URL로 자동 폴백 | `https://open.spotify.com/search/{encodedQuery}` |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자는 토큰 만료를 인지하지 못하고 중단 없이 음원 검색 및 차트 메타데이터를 이용할 수 있습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 클라이언트 자격증명 발급 실패 시 SpotifyRepositoryError.unauthorized 발생
- **연관 정책 / 안건**:
- [CHT-010: 차트 아이템 Spotify 딥링크](../CHT/CHT-010-item-selection-spotify-deeplink.md)
- [SET-001: Spotify 계정 연동](../SET/SET-001-spotify-account-connection.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Core/Infrastructure/Spotify/SpotifyAppService.swift:50-88`

### 주요 값 및 원문 표현식
- `Fallback URL 형식: https://open.spotify.com/search/{encodedQuery}`

### 검증 방법
- `없음`

### 비고
- `날씨 추천(BFF 큐레이션) 경로의 Spotify 토큰 발급·갱신 책임은 서버로 이동 (COM-005 참조). 검색/차트 경로의 클라이언트 토큰 갱신은 이 정책을 유지하며, 이관 여부는 OQ-COM-001에서 검토`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-16 비고 갱신 (BFF 도입에 따른 책임 이동 명시)`
</details>
