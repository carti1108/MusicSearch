# TrackRow

> 상태: 초안 · Figma: [TrackRow](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz?node-id=5-86) · 토큰: [tokens.json](../tokens/tokens.json)

## 목적
목록에서 트랙 하나를 보여주는 기본 행. 앱 전체 트랙 목록의 단일 기준.

## 대체 대상
- Features/TrackSearch/.../TrackListCell.swift
- Features/Chart/.../RankListCell.swift (아트·텍스트 부분)
- Features/Archive/ArchiveMain/.../TrackRowItemView.swift
- Features/Archive/ArchiveFolderDetail/.../DetailTrackRowItemView.swift
- ArchiveSearchView·ArchiveTrackSearchView의 인라인 행

## 해부도
1. GlassContainer 표면 (전체 배경)
2. Artwork (leading)
3. 제목 (1줄, 말줄임)
4. 보조 텍스트 (아티스트, 1줄)
5. 보조 정보 슬롯 (선택: 장르 칩, 평점, 순위)
6. trailing 슬롯 (선택: 더보기 버튼, 재생 표시, 보관 표시)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `size` | compact | regular | compact = 아트 48pt, regular = 아트 56pt |
| `state` | default | playing | saved | playing: 이퀄라이저 표시 + surface medium (COM-009), saved: 보관 아이콘 (ARC-016) |
| `surface` | weak | medium | 목록 기본은 weak. playing이면 medium |

## 사용 토큰
- `semantic.color.text.primary`
- `semantic.color.text.secondary`
- `semantic.typography.title.md`
- `semantic.typography.body.sm`
- `semantic.size.artwork.compact`
- `semantic.size.artwork.regular`
- `semantic.space.xs`
- `semantic.space.sm`
- `semantic.radius.lg`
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
- VoiceOver: 행 전체를 하나의 요소로 묶고 "제목, 아티스트" 순으로 읽는다. playing/saved는 값으로 덧붙인다 ("재생 중", "보관됨").
- 행 높이는 최소 44pt.
- Dynamic Type 접근성 크기에서는 제목·아티스트를 2줄까지 허용하고 아트 크기는 고정.

## 관련 정책
- COM-009 (미리듣기 상태 표시)
- ARC-016 (보관됨 표시)

## 제스처
탭·롱프레스·더블탭·스와이프는 컴포넌트가 처리하지 않는다. 기능 모듈의 셀/화면이 제스처를 붙이고, 컴포넌트에는 결과 상태만 넘긴다.

## Android 매핑
Composable `TrackRow(size, state, surface, ...)`, 슬롯은 `@Composable` 람다.
