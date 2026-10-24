# SectionHeader

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `SectionHeader` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSSectionHeader` (MusicSearch/Core/DesignSystem/Sources/Components/SectionHeader/DSSectionHeader.swift)

## 목적
목록·화면 구역의 제목.

## 대체 대상
- WeatherRecommendation·MusicDigging의 sectionTitleLabel (UILabel)
- Settings·AddArchive·ArchiveFilterSheet의 Section(header:)

## 해부도
1. 제목
2. trailing 액션 버튼 (선택, 예: "전체 보기")

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `action` | none | text | icon | text = "전체 보기", icon = 필터 (보관함) |
| `title` | Text 속성 |  |

## 사용 토큰
- `semantic.color.text.primary`
- `semantic.color.text.secondary`
- `semantic.typography.headline.md`
- `semantic.typography.label.md`
- `semantic.space.md`
- `semantic.space.xs`

## 접근성
- 헤더 특성 부여 (VoiceOver 로터로 이동 가능).

## 관련 정책
- 없음

## 제스처
해당 없음.

## Android 매핑
Composable + semantics { heading() }.
