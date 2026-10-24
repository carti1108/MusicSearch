# PodiumCard

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `PodiumCard` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSPodiumCard` (MusicSearch/Core/DesignSystem/Sources/Components/Podium/DSPodiumCard.swift)

## 목적
차트 1~3위 카드. 큰 순위 숫자가 글래스 카드 왼쪽 위에 겹치고, 1위는 크고 높게 놓인다.

## 대체 대상
- Features/Chart/Feature/Sources/Views/Cells/PodiumCell.swift

## 해부도
1. GlassContainer 표면 (weak, radius.xl)
2. RankBadge `kind=podium-first|podium-other` (왼쪽 위, 카드 밖으로 겹침)
3. Artwork (1위 96, 2·3위 72)
4. 이름 (최대 2줄, 가운데)
5. TrendIndicator

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `rank` | 1 | 2 | 3 | 1위: 카드 폭 124, 이름 title/md / 2·3위: 폭 104, 이름 label/md |
| `name` | Text 속성 |  |

## 사용 토큰
- `semantic.color.text.primary`
- `semantic.typography.title.md`
- `semantic.typography.label.md`
- `semantic.space.sm`
- `semantic.space.xs`
- `semantic.radius.xl`
- `semantic.color.card.weak.fill`
- `semantic.color.card.weak.stroke`
- `semantic.color.card.medium.fill`
- `semantic.color.card.medium.stroke`
- `semantic.color.card.shadow`
- `semantic.effect.card.weak.blur`
- `semantic.effect.card.medium.blur`
- `semantic.effect.card.shadow.radius`
- `semantic.effect.card.shadow.y`

## 접근성
- VoiceOver: "<n>위, 이름, 등락" 한 요소로 읽는다.
- 숫자는 장식이 아니라 정보 — 대비 유지.

## 관련 정책
- CHT 정책 (순위 표시)

## 제스처
탭·롱프레스·더블탭·스와이프는 컴포넌트가 처리하지 않는다. 기능 모듈의 셀/화면이 제스처를 붙이고, 컴포넌트에는 결과 상태만 넘긴다.

## 비고
차트 초기 화면에서는 포디움만 가운데에 보이고, 스크롤하면 4위부터 TrackRow(rank+trend) 목록이 이어진다. 1위는 앱에서 1.05배·위로, 2·3위는 0.85배·아래로 변환된다 (코드 기준).

## Android 매핑
Composable `PodiumCard(rank, ...)`.
