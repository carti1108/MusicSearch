# Chip

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `Chip` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSChip` (MusicSearch/Core/DesignSystem/Sources/Components/Chip/DSChip.swift)

## 목적
짧은 라벨 하나. 필터 선택, 태그 표시, 직접 입력한 태그(삭제 가능)에 쓴다.

## 대체 대상
- TrackRowItemView·DetailTrackRowItemView의 장르 칩 (패딩 8/4)
- ArchiveView 필터 칩 (12/6)
- AddArchiveView 태그 칩 (10/6, 삭제 X)

## 해부도
1. 캡슐 배경
2. 라벨
3. trailing 삭제 버튼 (input만)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `kind` | filter | tag | input | filter는 선택 가능, tag는 표시 전용, input은 삭제 버튼 포함 (ARC-017) |
| `selected` | false | true | filter만. true면 accent.primary 채움 + text.onAccent |

## 사용 토큰
- `semantic.color.surface.overlay`
- `semantic.color.accent.primary`
- `semantic.color.text.primary`
- `semantic.color.text.onAccent`
- `semantic.typography.label.md`
- `semantic.space.xs`
- `semantic.space.xxs`
- `semantic.radius.full`

## 접근성
- filter: 버튼 특성 + 선택 상태를 읽는다.
- input의 삭제 버튼: "<태그> 삭제" 라벨, 터치 영역 44pt (시각 크기와 별개로 확장).

## 관련 정책
- ARC-017 (커스텀 태그)

## 제스처
해당 없음.

## Android 매핑
Material3 FilterChip/InputChip을 토큰으로 스타일링.
