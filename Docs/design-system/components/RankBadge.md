# RankBadge

> 상태: 초안 · Figma: [RankBadge](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz?node-id=4-25) · 토큰: [tokens.json](../tokens/tokens.json)

## 목적
차트 순위 숫자 표시.

## 대체 대상
- PodiumCell·RankListCell의 중복 rankColor(_:) (systemYellow/systemGray/systemOrange/systemGray5)

## 해부도
1. 순위 숫자

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `rank` | 1 | 2 | 3 | other | 1~3은 rank.first/second/third 색 |

## 사용 토큰
- `semantic.color.rank.first`
- `semantic.color.rank.second`
- `semantic.color.rank.third`
- `semantic.color.rank.other`
- `semantic.typography.headline.md`
- `semantic.typography.label.md`

## 접근성
- "<n>위"로 읽는다. 색에만 의존하지 않는다 (숫자가 정보).

## 관련 정책
- CHT 정책 (순위 표시)

## 제스처
해당 없음.

## Android 매핑
Composable `RankBadge(rank)`.
