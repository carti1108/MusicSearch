# Button

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `Button` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSButton`, `DSIconButton` (MusicSearch/Core/DesignSystem/Sources/Components/Button/DSButton.swift)

## 목적
사용자 동작 하나를 실행하는 버튼.

## 대체 대상
- BouncyButtonStyle 사용처
- SettingsView의 borderless + error 채움 버튼
- ArchiveHeaderView 원형 아이콘 버튼
- ArchiveView 플로팅 + 버튼

## 해부도
1. 배경 (primary·floating = 흰색, secondary·icon = 글래스 medium, destructive = status.error)
2. 라벨 또는 아이콘
3. 로딩 인디케이터 (loading)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `kind` | primary | secondary | destructive | icon | floating | primary = 흰 캡슐(저장), secondary = 글래스 캡슐(취소), icon = 글래스 원형 44pt (검색·폴더·뒤로·닫기, 아이콘 교체), floating = 흰 원형 56pt + |
| `state` | default | pressed | disabled | loading | pressed는 0.96 스케일 (기존 BouncyButtonStyle 유지) |
| `label` | Text 속성 |  |

## 사용 토큰
- `semantic.color.accent.primary`
- `semantic.color.text.onAccent`
- `semantic.color.surface.overlay`
- `semantic.color.text.primary`
- `semantic.color.status.error`
- `semantic.color.text.disabled`
- `semantic.typography.title.md`
- `semantic.space.md`
- `semantic.space.sm`
- `semantic.radius.full`
- `semantic.size.touchTarget`

## 접근성
- 모든 kind 최소 44×44pt.
- icon/floating은 접근성 라벨 필수.
- loading 중에는 "불러오는 중" 값을 읽고 탭 비활성.

## 관련 정책
- 없음

## 제스처
해당 없음.

## Android 매핑
Material3 Button 계열을 토큰으로 스타일링.
