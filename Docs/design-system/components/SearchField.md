# SearchField

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `SearchField` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSSearchField` (MusicSearch/Core/DesignSystem/Sources/Components/SearchField/DSSearchField.swift)
> **분류: 시스템 크롬 참고 ([ADR-0009](../../adr/ADR-0009-system-chrome-platform-native.md), 2026-10-25)** — 앱 화면의 검색은 플랫폼 기본 검색바를 쓴다. iOS는 `UISearchController`(UIKit)·`.searchable`(SwiftUI), Android는 Material 3 `SearchBar`. 이 문서와 `DSSearchField`는 디자인 참고·카탈로그용으로 남긴다.

## 목적
검색어 입력창 하나. 앱의 모든 검색 입력의 기준.

## 대체 대상
- ArchiveSearchView 커스텀 필드 (44pt, surfaceContainerLow, r10)
- ArchiveTrackSearchView 커스텀 필드 (padding 10, surfaceContainer, r10)
- TrackSearchViewController의 UISearchController 수동 스타일링

## 해부도
1. 캡슐 배경 (surface.overlay, radius.full)
2. 돋보기 아이콘
3. 입력 텍스트 / 플레이스홀더 "아티스트, 곡 제목 검색"
4. 지우기 버튼 (filled일 때)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `state` | empty | focused | filled | focused는 border.default 테두리 |

## 사용 토큰
- `semantic.color.surface.overlay`
- `semantic.color.border.default`
- `semantic.color.text.primary`
- `semantic.color.text.secondary`
- `semantic.typography.body.md`
- `semantic.space.sm`
- `semantic.radius.full`
- `semantic.size.touchTarget`

## 접근성
- 높이 최소 44pt.
- 지우기 버튼 라벨 "검색어 지우기".

## 관련 정책
- SRC-001 (검색어 검증은 화면/도메인이 처리, 컴포넌트는 입력만)

## 제스처
해당 없음.

## 비고
(ADR-0009 이전) 검색 화면에서는 오른쪽에 Button `kind=icon`(닫기)이 붙는다. 이제 취소·지우기는 시스템 검색바가 맡는다.

## Android 매핑
Material 3 `SearchBar` (시스템 크롬, ADR-0009). 색은 토큰을 테마로 매핑한다.
