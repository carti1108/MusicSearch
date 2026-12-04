# [CHT-008] 포디움 셀 1위 강조 규격

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 포디움 셀 (`PodiumCell`, `ChartViewController`) | `Features/Chart/Feature` | 2026-12-03 |

---

## 1. 정책 개요
시상대에서 1위 항목이 한눈에 돋보이도록 **2/3위 대비 확대 배율(Scale 1.05), 상단 돌출 배치(yOffset -14pt), 대형 폰트(54pt)**를 적용합니다.

---

## 2. 상세 규칙 및 기준
| 순위 | 크기 배율 (Scale) | 수직 오프셋 (Y-Offset) | 순위 숫자 폰트 크기 | 시각적 특징 |
| :---: | :---: | :---: | :---: | :--- |
| **1위 (중앙)** | **`1.05` (확대)** | **`-14pt` (위로 돌출)** | **`54pt` (볼드)** | 골드 테두리 및 대형 썸네일 |
| **2위 (좌측)** | `0.85` (축소) | `+18pt` (아래 배치) | `42pt` | 실버 톤 |
| **3위 (우측)** | `0.85` (축소) | `+18pt` (아래 배치) | `42pt` | 브론즈 톤 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 전체 포디움 영역 높이는 기기 높이에 따라 280~320pt로 자동 조절되어 균형 잡힌 비율을 보여줍니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [CHT-004: 포디움 분할](./CHT-004-podium-partitioning-and-threshold.md)
- [CHT-006: 1위 배경 크로스페이드](./CHT-006-first-place-artwork-crossfade.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/Views/Cells/PodiumCell.swift:148-175; MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:295`

### 주요 값 및 원문 표현식
- `1위: scale 1.05, yOffset -14pt, 54pt 폰트 / 2·3위: scale 0.85, yOffset 18pt, 42pt 폰트, 포디움 높이 280~320pt`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
