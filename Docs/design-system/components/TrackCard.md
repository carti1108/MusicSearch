# TrackCard

> 상태: 초안 · Figma: [TrackCard](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz?node-id=5-129) · 토큰: [tokens.json](../tokens/tokens.json)

## 목적
큰 앨범아트 중심의 트랙 카드. 디깅 캐러셀·추천 카드에 쓴다.

## 대체 대상
- Features/TrackSearch/.../TrackCardCell.swift
- Features/MusicDigging/.../TrackCarouselCell.swift
- Features/MusicDigging/.../SeedTrackView.swift

## 해부도
1. GlassContainer 표면
2. Artwork (상단, 정사각형)
3. 제목
4. 보조 텍스트 (아티스트)
5. 상태 표시 (playing/saved)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `size` | medium | large | medium = 캐러셀, large = 시드 트랙 |
| `state` | default | playing | saved | TrackRow와 같은 의미 |

## 사용 토큰
- `semantic.color.text.primary`
- `semantic.color.text.secondary`
- `semantic.typography.headline.md`
- `semantic.typography.title.md`
- `semantic.typography.body.sm`
- `semantic.space.sm`
- `semantic.space.md`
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
- VoiceOver: "제목, 아티스트" + 상태 값.
- Dynamic Type: 텍스트는 줄바꿈 허용, 카드 높이가 늘어난다.

## 관련 정책
- COM-009
- ARC-016 (카드형 더블탭 보관은 셀이 처리)

## 제스처
탭·롱프레스·더블탭·스와이프는 컴포넌트가 처리하지 않는다. 기능 모듈의 셀/화면이 제스처를 붙이고, 컴포넌트에는 결과 상태만 넘긴다.

## Android 매핑
Composable `TrackCard(size, state, ...)`.
