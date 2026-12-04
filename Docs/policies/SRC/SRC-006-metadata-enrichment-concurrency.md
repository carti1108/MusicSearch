# [SRC-006] 트랙 메타데이터 보강 동시성 제한

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 메타데이터 보강 UseCase (`EnrichTracksUseCaseImpl`) | `Features/TrackSearch/Shared/Domain` | 2026-12-04 |

---

## 1. 정책 개요
검색 결과 트랙에 대해 고화질 앨범 아트 및 부가 정보를 비동기 수집할 때, **과도한 트래픽을 방지하기 위해 동시 요청을 최대 8개로 제한**합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규격 및 설정값 | 비고 |
| :--- | :---: | :--- |
| **최대 동시 요청 수** | **최대 8개 병렬** (`maxConcurrentInfoRequests = 8`) | Swift Concurrency `TaskGroup` 제어 |
| **보강 건너뛰기 조건** | 이미 고화질 썸네일 URL이 존재하는 트랙 | 불필요한 네트워크 호출 차단 |
| **보강 폴백 경로** | Spotify 단건 검색 실패 시 원본 정보 유지 | Last.fm 폴백은 ADR-0018로 제거 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 검색 리스트가 렌더링된 후 앨범 아트와 고화질 이미지가 최대 8개씩 병렬로 빠르게 채워집니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 둘 다 실패할 경우 원본 트랙 메타데이터 유지 반환
- **연관 정책 / 안건**:
- [SRC-005: 검색 소스 폴백](./SRC-005-search-source-fallback.md)
- [COM-001: 이미지 로딩 재시도 정책](../COM/COM-001-remote-image-loading-retry.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Shared/Domain/Sources/EnrichTracksUseCaseImpl.swift:19, 24, 31-75`

### 주요 값 및 원문 표현식
- `최대 동시 요청 수 8개 (maxConcurrentInfoRequests = 8), Spotify 단건 검색 limit = 1`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-04 보강 폴백에서 Last.fm 상세 조회 제거, Spotify 실패 시 원본 유지 (ADR-0018)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
