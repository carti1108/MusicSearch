# TrendIndicator

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `TrendIndicator` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSTrendIndicator` (MusicSearch/Core/DesignSystem/Sources/Components/Rank/DSTrendIndicator.swift)

## 목적
순위 등락 표시 (▲/▼/–).

## 대체 대상
- PodiumCell·RankListCell의 중복 trend 라벨 로직 (systemGreen/systemRed/systemGray)

## 해부도
1. 방향 기호
2. 변동 폭 숫자 (선택)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `trend` | up | down | flat |  |

## 사용 토큰
- `semantic.color.trend.up`
- `semantic.color.trend.down`
- `semantic.color.trend.flat`
- `semantic.typography.label.sm`

## 접근성
- "<n>계단 상승/하락", "변동 없음"으로 읽는다. 색에만 의존하지 않는다 (기호가 정보).

## 관련 정책
- CHT 정책 (등락 표시)

## 제스처
해당 없음.

## Android 매핑
Composable `TrendIndicator(trend, delta)`.
