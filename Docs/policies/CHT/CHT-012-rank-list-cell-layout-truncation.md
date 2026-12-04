# [CHT-012] 4위 이하 리스트 셀 규격 및 1줄 말줄임

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 순위 리스트 셀 (`RankListCell`) | `Features/Chart/Feature` | 2026-12-03 |

---

## 1. 정책 개요
포디움 아래에 배치되는 4위 이하 차트 셀의 **정밀 치수 규격(썸네일 48x48pt, 순위 최소 폭 28pt) 및 텍스트 줄 수 규칙(기본 1줄, 접근성 글자 크기 2줄)**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| UI 컴포넌트 | 레이아웃 치수 | 줄바꿈 및 스타일 |
| :--- | :--- | :--- |
| **셀 마진** | 행 안쪽 상하 8pt(`DSSpacing.xs`), 좌우 12pt(`DSSpacing.sm`). 화면 좌우 여백 16pt는 유지 | 그룹 카드 스타일 패딩 |
| **순위 번호 라벨** | **최소 너비 28pt**, 중앙 정렬 (큰 글자에서 숫자가 잘리지 않게 늘어남) | 볼드 숫자 표기 |
| **썸네일 이미지** | **48 x 48pt** (코너 라운드 `8pt`, `DSSize.artworkCompact`) | 정사각형 썸네일 |
| **제목 / 아티스트** | 가변 너비 (남은 공간 차지) | **기본 1줄, 접근성 글자 크기에서 최대 2줄**, 말줄임 (꼬리) |
| **트렌드 인디케이터** | 너비 **32pt 고정**, 가운데 정렬 (큰 글자에서 50%까지 축소) | `▲`, `▼`, `-` 표기 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 기본 글자 크기에서는 긴 곡명이나 아티스트명도 말줄임(...) 처리되어 1줄 행을 유지합니다.
- 접근성 글자 크기에서는 제목·아티스트가 2줄까지 늘어나고 행 높이도 함께 늘어납니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [CHT-005: 순위 변동 트렌드 데이터](./CHT-005-mock-trend-in-production.md)
- [CHT-007: 스크롤 크로스페이드 패럴랙스](./CHT-007-crossfade-and-parallax-scroll.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/Views/Cells/RankListCell.swift:16-30 (DSTrackRow compact); MusicSearch/Core/DesignSystem/Sources/Components/Rank/DSRankBadge.swift:33 (순위 폭); MusicSearch/Core/DesignSystem/Sources/Components/Rank/DSTrendIndicator.swift:5-6 (등락 폭·축소); MusicSearch/Core/DesignSystem/Sources/Components/Track/DSTrackRow.swift:177 (줄 수)`

### 주요 값 및 원문 표현식
- `썸네일 48x48pt(r8), 순위 최소 폭 28pt, 트렌드 32pt(50%까지 축소), 기본 1줄·접근성 글자 크기 2줄`

### 검증 방법
- `없음`

### 비고
- `디자인 시스템 이전(2026-10-24, RankListCell → DSTrackRow(size: .compact, rank:, trend:))으로 이 치수·줄 수가 앱에 적용됨.`

### 변경 이력
- `2026-12-03 폐기: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 제거 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-24 디자인 시스템(Figma 확정) 기준으로 치수·줄 수 갱신, 이전 후 적용`
- `2026-10-25 디자인 시스템 이전에 따른 근거 코드 위치 갱신 (규칙 변경 없음)`
</details>
