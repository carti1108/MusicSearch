# [CHT-002] 세그먼트 전환 인메모리 캐시 및 스크롤 복원

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 차트 화면 (`ChartInteractor`, `ChartViewController`) | `Features/Chart/Feature` | 2026-12-03 |

---

## 1. 정책 개요
Top Tracks와 Top Artists 탭 간 전환 시 불필요한 네트워크 재조회를 방지하기 위해 **인메모리 캐시를 유지하고, 각 탭의 직전 스크롤 오프셋을 자동 복원**합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 관리 방식 | 효과 |
| :--- | :--- | :--- |
| **섹션 데이터 캐시** | `cachedSectionsByType: [Int: ChartSections]` | 탭 전환 시 로딩 지연 없는 즉각 렌더링 |
| **스크롤 오프셋 복원** | `segmentOffsets: [Int: CGPoint]` | 이전 탭에서 탐색하던 스크롤 위치 유지 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자가 Top Tracks에서 50위까지 스크롤한 뒤 Top Artists로 넘어갔다가 다시 Top Tracks로 돌아와도 50위 위치와 데이터가 그대로 유지됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 새로고침 시에는 현재 탭의 캐시가 무효화됩니다 (`CHT-003`)
- **연관 정책 / 안건**:
- [CHT-001: 차트 탭 구성](./CHT-001-default-chart-segment.md)
- [CHT-003: 캐시 무효화 범위](./CHT-003-refresh-cache-invalidation-scope.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:41, 70-76; MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:150-158, 258-278`

### 주요 값 및 원문 표현식
- `cachedSectionsByType: [Int: ChartSections], segmentOffsets: [Int: CGPoint]`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
