# [CHT-005] 순위 변동 트렌드 데이터 생성

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 차트 화면 (`ChartInteractor`, `PodiumCell`, `RankListCell`) | `Features/Chart/Feature` | 2026-12-03 |

---

## 1. 정책 개요
Last.fm의 순위 변동 이력 부재를 보완하기 위해 임시로 적용된 **1위 보합 및 2위 이하 난수(-5~+5) 트렌드 생성 규격**입니다.

---

## 2. 상세 규칙 및 기준
| 순위 | 변동 생성 공식 | UI 노출 포맷 | 색상 규격 |
| :---: | :--- | :--- | :--- |
| **1위** | 고정 0 (변동 없음) | `-` (보합) | 그레이 |
| **2위 이하 (상승)** | `+N` (양수 난수) | `▲ N` | 레드 / 핑크 |
| **2위 이하 (하강)** | `-N` (음수 난수) | `▼ N` | 블루 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 차트 아이템 옆에 순위 변동 인디케이터가 노출되어 역동적인 차트 느낌을 제공합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-CHT-003: 프로덕션 난수 생성 정리](../open-questions.md#oq-cht-003-프로덕션-코드의-순위-변동-난수-생성-cht-005)
- [CHT-012: 리스트 셀 규격](./CHT-012-rank-list-cell-layout-truncation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:181, 199; MusicSearch/Features/Chart/Feature/Sources/Views/Cells/PodiumCell.swift:176-186`

### 주요 값 및 원문 표현식
- `let mockTrend = (rank == 1) ? 0 : Int.random(in: -5...5)`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-CHT-003 관련 (프로덕션 배포 전 Mock 난수 제거 및 고정값 정리 필요)`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
