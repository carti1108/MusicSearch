# [WTR-006] 화면 캐시, 네트워크 캐시 및 갱신 주기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 날씨 인터랙터 및 네트워크 (`WeatherRecommendationInteractor`, `WeatherAPI`, `LastFMAPI`) | `Features/WeatherRecommendation/Feature` | 2026-10-15 |

---

## 1. 정책 개요
날씨 화면의 **인메모리 유지 정책(자동 재호출 없음)과 백그라운드 자동 갱신(TTL) 부재 및 당겨서 새로고침 수동 갱신 규칙**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 캐시 계층 | 캐시 전략 | 갱신 트리거 |
| :--- | :--- | :--- |
| **화면 메모리 캐시** | `currentTracks`가 있으면 화면 재진입 시 재호출 생략 | 당겨서 새로고침 (Pull-to-Refresh) 시에만 초기화 |
| **자동 갱신 주기 (TTL)** | **없음 (0분)** | 앱 백그라운드 복귀나 시간 경과에 따른 자동 갱신 없음 |
| **네트워크 API 캐시** | WeatherAPI: `.memory` / LastFMAPI: `.disk` | 시스템 URLCache 정책 준수 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 탭을 다른 곳으로 이동했다가 다시 날씨 탭으로 돌아와도 이전 추천 곡들이 즉시 노출됩니다.
- 새로운 날씨 음악을 듣고 싶으면 사용자가 화면을 아래로 당겨서 새로고침해야 합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 수동 당겨서 새로고침 시에만 강제 재호출
- **연관 정책 / 안건**:
- [WTR-004: 날씨 태그 매핑](./WTR-004-weather-to-mood-tag-random-mapping.md)
- [CHT-002: 세그먼트 캐시 정책](../CHT/CHT-002-segment-cache-and-scroll-restore.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/WeatherRecommendation/Feature/Sources/WeatherRecommendationInteractor.swift:56-101; MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherAPI.swift:35-37`

### 주요 값 및 원문 표현식
- `자동 갱신 주기: 없음 (0분), 날씨 API: Memory Cache, Last.fm API: Disk Cache`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
