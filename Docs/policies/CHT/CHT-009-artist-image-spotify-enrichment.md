# [CHT-009] 아티스트 이미지 Spotify 비동기 보강

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 차트 아티스트 보강 (`FetchChartTopArtistsUseCaseImpl`, `SpotifyArtistImageService`) | `Features/Chart/Shared/Domain` | 2026-12-03 |

---

## 1. 정책 개요
Last.fm API에서 전달되지 않는 Top Artists 프로필 사진을 채우기 위해, **Spotify 아티스트 검색 API를 병렬(최대 8개) 호출하여 최고 해상도 이미지를 자동 주입**합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규격 및 설정 | 세부 내용 |
| :--- | :---: | :--- |
| **동시 요청 제한** | **최대 8개** (`maxConcurrentRequests = 8`) | TaskGroup 동시성 제어 |
| **Spotify 검색 파라미터** | `limit: 1` | 가장 정확한 1순위 아티스트 매칭 |
| **이미지 해상도 선택** | `width`가 가장 큰 이미지 채택 | 최고화질 원본 선택 및 HTTPS 강제 변환 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- Top Artists 탭 진입 시 텍스트가 먼저 뜨고, 8개씩 빠르게 프로필 원형 이미지가 채워집니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: Spotify 이미지 조회 실패 시 기본 마이크 플레이스홀더 노출
- **연관 정책 / 안건**:
- [SRC-006: 검색 메타데이터 보강 동시성](../SRC/SRC-006-metadata-enrichment-concurrency.md)
- [COM-001: 원격 이미지 로딩 재시도](../COM/COM-001-remote-image-loading-retry.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Shared/Domain/Sources/FetchChartTopArtistsUseCaseImpl.swift:28-34; MusicSearch/Core/Infrastructure/Spotify/SpotifyArtistImageService.swift:55, 77-86`

### 주요 값 및 원문 표현식
- `동시 요청 제한 maxConcurrentRequests = 8, Spotify 아티스트 검색 limit = 1`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
