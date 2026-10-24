# RankBadge

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `RankBadge` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSRankBadge` (MusicSearch/Core/DesignSystem/Sources/Components/Rank/DSRankBadge.swift)

## 목적
차트 순위 숫자 표시. 목록 행 안의 작은 숫자와 포디움 위에 겹치는 큰 숫자.

## 대체 대상
- PodiumCell·RankListCell의 중복 rankColor(_:) (systemYellow/systemGray/systemOrange/systemGray5)

## 해부도
1. 순위 숫자

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `kind` | list | podium-first | podium-other | list = title/md 흰색 (행 안, 폭 28 고정), podium-first = rank/lg(54, Black) 흰색, podium-other = rank/md(42, Black) text.secondary |

## 사용 토큰
- `semantic.color.text.primary`
- `semantic.color.text.secondary`
- `semantic.typography.title.md`
- `semantic.typography.rank.lg`
- `semantic.typography.rank.md`

## 접근성
- "<n>위"로 읽는다. 색에만 의존하지 않는다 (숫자가 정보).

## 관련 정책
- CHT 정책 (순위 표시)

## 제스처
해당 없음.

## 비고
앱 화면에서는 순위 숫자가 흰색·회색이다. 기존 `rankColor(_:)`(systemYellow/Gray/Orange)에 대응하던 `color.rank.*` 토큰은 쓰이지 않아 삭제했다 (2026-10-24). 이전 시 `rankColor(_:)` 중복 코드도 함께 제거한다.

## Android 매핑
Composable `RankBadge(rank)`.
