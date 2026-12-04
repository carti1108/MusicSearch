# [CHT-001] 기본 차트 세그먼트 및 탭 구성

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 차트 화면 (`Chart`) | `Features/Chart` | 2026-12-03 |

---

## 1. 정책 개요
차트 화면 최초 진입 시의 기본 세그먼트와 상단 2개 탭(Top Tracks / Top Artists)의 시각 디자인 및 아이콘 규격을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 탭 구분 | 인덱스 | SF Symbols 아이콘 | 영문 타이틀 | 최초 진입 시 상태 |
| :--- | :---: | :--- | :--- | :---: |
| **Top Tracks** | `0` | `flame.fill` | `Top Tracks` | **기본 선택 (Selected)** |
| **Top Artists** | `1` | `music.mic` | `Top Artists` | 대기 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 상단 세그먼트 컨트롤 높이는 38pt로 고정되어 터치가 용이합니다.
- 사용자가 탭을 누르면 선택 인디케이터가 부드럽게 이동하며 해당 차트 데이터로 즉각 전환됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [CHT-002: 세그먼트 캐시 및 스크롤 복원](./CHT-002-segment-cache-and-scroll-restore.md)
- [CHT-011: 차트 UI 문구 표준](./CHT-011-chart-ui-texts-and-errors.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:38, 64; MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:78-92; MusicSearch/Features/Chart/Feature/Sources/Models/ChartType.swift:8-11`

### 주요 값 및 원문 표현식
- `기본값 인덱스 0 (`currentType: ChartType = .tracks`), 세그먼트 컨트롤 높이 38pt, 아이콘 `flame.fill`(Top Tracks) 및 `music.mic`(Top Artists)`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
