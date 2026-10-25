# GlassContainer

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `GlassContainer` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSGlassContainer`, `dsSurface` (MusicSearch/Core/DesignSystem/Sources/Components/Surface/DSSurface.swift)

## 목적
콘텐츠 카드 표면 스타일의 유일한 정의 지점.

## 대체 대상
- DesignSystem.swift의 .liquidGlass(cornerRadius:) (2026-10-25 삭제)
- RankListCell·PodiumCell의 UIVisualEffectView + white 0.15 테두리

## 해부도
1. 채움 (card.*.fill, blur > 0이면 머티리얼 위에)
2. 테두리 (card.*.stroke)
3. 그림자 (card.shadow)
4. 모서리 클립

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `strength` | weak | medium | 목록 행은 weak, 강조(재생 중·토스트)는 medium |

## 사용 토큰
- `semantic.color.card.weak.fill`
- `semantic.color.card.weak.stroke`
- `semantic.color.card.medium.fill`
- `semantic.color.card.medium.stroke`
- `semantic.color.card.shadow`
- `semantic.effect.card.weak.blur`
- `semantic.effect.card.medium.blur`
- `semantic.effect.card.shadow.radius`
- `semantic.effect.card.shadow.y`
- `semantic.radius.lg`
- `semantic.radius.xl`

## 접근성
- 장식 요소. 대비 검사는 위에 올라가는 텍스트 기준 (토큰 검증기가 surface 토큰으로 검사).

## 관련 정책
- 없음

## 제스처
해당 없음.

## 비고
사용자 결정: 카드 스타일은 나중에 바뀔 수 있다. 다른 컴포넌트는 표면을 직접 그리지 않고 반드시 GlassContainer를 쓴다. Apple Liquid Glass(`glassEffect`)는 쓰지 않는다 (시스템 크롬 전용).

## Android 매핑
같은 토큰으로 구현. 블러는 API 31+ RenderEffect, 미만은 채움+테두리만.
