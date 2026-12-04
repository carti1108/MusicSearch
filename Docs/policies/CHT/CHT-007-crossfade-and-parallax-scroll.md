# [CHT-007] 스크롤 연동 포디움/리스트 상호 크로스페이드

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 차트 뷰 컨트롤러 (`ChartViewController`) | `Features/Chart/Feature` | 2026-12-03 |

---

## 1. 정책 개요
스크롤을 내릴 때 상단 **포디움은 위로 축소되며 서서히 사라지고(Fade-Out), 하단 리스트는 아래에서 올라오며 선명해지는(Fade-In) 패럴랙스 인터랙션**을 규정합니다.

---

## 2. 상세 규칙 및 기준
| 요소 | 동작 및 투명도 (Alpha) | 변환 거리 (Fade Distance) |
| :--- | :--- | :--- |
| **포디움 (1~3위)** | 스크롤 시 위로 밀려 올라가며 `1.0 → 0.0` 페이드아웃 | 화면 높이의 22% (최소 120pt, 최대 180pt) |
| **순위 리스트 (4위~)** | 아래에서 자연스럽게 밀려 올라오며 `0.0 → 1.0` 페이드인 | 상기 거리와 1:1 역비례 연동 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 스크롤을 맨 위로 올리면 포디움이 완전한 100% 투명도로 복원됩니다.
- 스크롤을 아래로 내리면 포디움이 감춰지며 4위 이하 리스트 탐색에 완전히 집중할 수 있습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: offsetY <= 0 (바운스)일 때는 포디움 alpha 1.0 유지
- **연관 정책 / 안건**:
- [CHT-004: 포디움 분할](./CHT-004-podium-partitioning-and-threshold.md)
- [CHT-012: 순위 리스트 셀 규격](./CHT-012-rank-list-cell-layout-truncation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:373-406`

### 주요 값 및 원문 표현식
- `fadeDistance = min(max(collectionView.bounds.height * 0.22, 120), 180), progress = max(0, min(1, offsetY / fadeDistance))`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
