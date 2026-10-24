# TrackCard

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `TrackCard` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSTrackCard` (MusicSearch/Core/DesignSystem/Sources/Components/Track/DSTrackCard.swift)

## 목적
앨범아트 중심의 트랙 카드. 날씨 추천·디깅의 커버플로우 캐러셀과 디깅 시드 카드에 쓴다.

## 대체 대상
- Features/TrackSearch/.../TrackCardCell.swift
- Features/MusicDigging/.../TrackCarouselCell.swift
- Features/MusicDigging/.../SeedTrackView.swift

## 해부도
1. overlay: Artwork가 카드 전체를 채우고, 하단 스크림(검정 0→75%) 위에 제목·부제를 겹침 (디깅)
2. caption: Artwork 아래에 제목·부제를 가운데 정렬 (날씨 추천)
3. 상태 표시 (playing 이퀄라이저 / saved 아이콘)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `layout` | overlay | caption |  |
| `size` | medium | large | overlay: medium 220×260(캐러셀), large 300×250(시드) / caption: medium 140, large 200 아트 |
| `state` | default | playing | saved | TrackRow와 같은 의미 |
| `title / subtitle` | Text 속성 |  |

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

## 비고
캐러셀은 커버플로우다 (앱 코드: `CATransform3D` m34 = −1/500, 거리 비율 p에 따라 Y축 회전 p·π/4.5, 크기 1−0.25p, 투명도 1−0.5p, 가운데 카드가 위). 회전은 컴포넌트가 아니라 캐러셀 레이아웃(셀 쪽)이 담당한다. Figma에는 3D 변환이 없어 양옆 카드를 투영한 사다리꼴로 근사했다.

## Android 매핑
Composable `TrackCard(size, state, ...)`.
