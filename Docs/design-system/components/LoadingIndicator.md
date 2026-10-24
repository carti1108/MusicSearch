# LoadingIndicator

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `LoadingIndicator` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSLoadingIndicator` (MusicSearch/Core/DesignSystem/Sources/Components/Loading/DSLoadingIndicator.swift)

## 목적
진행 중임을 알리는 표시.

## 대체 대상
- Core/Util/LoadingPresentable.swift의 UIActivityIndicatorView
- SwiftUI ProgressView 사용처

## 해부도
1. 스피너
2. 반투명 배경 (fullscreen만)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `kind` | inline | fullscreen |  |

## 사용 토큰
- `semantic.color.text.secondary`
- `semantic.color.background.base`
- `semantic.space.md`

## 접근성
- "불러오는 중" 라벨, 나타날 때 VoiceOver 공지.

## 관련 정책
- 없음

## 제스처
해당 없음.

## 비고
Weather의 UIRefreshControl(당겨서 새로고침)은 시스템 컨트롤이라 대상이 아니다.

## Android 매핑
CircularProgressIndicator.
