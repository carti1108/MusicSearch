# [CHT-003] 새로고침 시 캐시 무효화 범위

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 차트 화면 (`ChartInteractor`) | `Features/Chart/Feature` | 2026-12-03 |

---

## 1. 정책 개요
당겨서 새로고침(Pull-to-Refresh) 또는 에러 발생 후 재시도 시, **현재 활성화된 활성 탭의 캐시만 무효화**하고 백그라운드 탭 캐시는 유지합니다.

---

## 2. 상세 규칙 및 기준
| 새로고침 대상 | 무효화 여부 | 동작 상세 |
| :--- | :---: | :--- |
| **현재 활성 탭** (예: Top Tracks) | **무효화 (Clear)** | `cachedSectionsByType[currentType] = nil` 후 API 재요청 |
| **비활성 백그라운드 탭** (예: Top Artists) | **유지 (Retain)** | 기존 캐시 보존 (불필요한 트래픽 억제) |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 당겨서 새로고침을 실행하면 현재 보고 있는 탭의 상단 인디케이터가 돌며 데이터가 최신으로 갱신됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 비활성화된 다른 세그먼트 캐시는 그대로 유지
- **연관 정책 / 안건**:
- [OQ-CHT-001: 전체 세그먼트 동시 갱신 검토](../open-questions.md#oq-cht-001-새로고침-시-타-세그먼트-캐시-유지-cht-003)
- [CHT-002: 세그먼트 캐시](./CHT-002-segment-cache-and-scroll-restore.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:84-87; MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:196-198`

### 주요 값 및 원문 표현식
- `self.cachedSectionsByType[self.currentType.rawValue] = nil`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-CHT-001 관련 (전체 차트 정합성을 위해 모든 탭 캐시를 함께 지울지 검토 중)`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
