# SegmentedControl

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `SegmentedControl` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `UISegmentedControl.applyDSStyle()` (MusicSearch/Core/DesignSystem/Sources/Components/Segmented/UISegmentedControl+DSStyle.swift)

## 목적
같은 화면 안 2~4개 보기 전환.

## 대체 대상
- ChartViewController UISegmentedControl
- ArchiveFolderView Picker(.segmented)

## 해부도
1. 시스템 세그먼트 컨트롤 (iOS 26+는 Liquid Glass)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `content` | icon | text | 차트는 icon (불꽃 = 트랙, 마이크 = 아티스트) |

## 사용 토큰
- `semantic.color.card.weak.fill`
- `semantic.color.card.weak.stroke`
- `semantic.color.accent.primary`
- `semantic.color.text.onAccent`
- `semantic.color.text.secondary`
- `semantic.typography.label.md`

## 접근성
- 시스템 컨트롤의 접근성 그대로.

## 관련 정책
- 없음

## 제스처
해당 없음.

## 비고
앱은 시스템 UISegmentedControl을 쓰고 선택 세그먼트를 흰색으로 스타일링한다. 이 문서는 그 스타일과 사용 규칙(세그먼트 2~4개, 아이콘이면 접근성 라벨 필수)을 기록한다.

## Android 매핑
Material3 SegmentedButton.
