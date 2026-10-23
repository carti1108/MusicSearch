# SearchField

> 상태: 초안 · Figma: [SearchField](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz?node-id=6-62) · 토큰: [tokens.json](../tokens/tokens.json)

## 목적
검색어 입력창 하나. 앱의 모든 검색 입력의 기준.

## 대체 대상
- ArchiveSearchView 커스텀 필드 (44pt, surfaceContainerLow, r10)
- ArchiveTrackSearchView 커스텀 필드 (padding 10, surfaceContainer, r10)
- TrackSearchViewController의 UISearchController 수동 스타일링

## 해부도
1. 돋보기 아이콘
2. 입력 텍스트 / 플레이스홀더
3. 지우기 버튼 (filled일 때)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `state` | empty | focused | filled | focused는 border.default 테두리 |

## 사용 토큰
- `semantic.color.surface.raised`
- `semantic.color.border.default`
- `semantic.color.text.primary`
- `semantic.color.text.secondary`
- `semantic.typography.body.md`
- `semantic.space.sm`
- `semantic.radius.md`
- `semantic.size.touchTarget`

## 접근성
- 높이 최소 44pt.
- 지우기 버튼 라벨 "검색어 지우기".

## 관련 정책
- SRC-001 (검색어 검증은 화면/도메인이 처리, 컴포넌트는 입력만)

## 제스처
해당 없음.

## Android 매핑
BasicTextField 기반 커스텀 Composable.
