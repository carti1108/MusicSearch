# EmptyState

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `EmptyState` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSEmptyState` (MusicSearch/Core/DesignSystem/Sources/Components/EmptyState/DSEmptyState.swift)

## 목적
보여줄 내용이 없을 때의 안내.

## 대체 대상
- ArchiveFolderView "폴더가 없습니다."
- ArchiveSearchView·ArchiveTrackSearchView "검색 결과가 없습니다."
- TrackSearchViewController 빈 결과 UILabel

## 해부도
1. 아이콘 (SF Symbol)
2. 제목
3. 설명 (선택)
4. 액션 버튼 (선택, Button secondary)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `action` | false | true |  |

## 사용 토큰
- `semantic.color.text.primary`
- `semantic.color.text.secondary`
- `semantic.typography.title.md`
- `semantic.typography.body.sm`
- `semantic.space.sm`
- `semantic.space.lg`

## 접근성
- 아이콘은 숨기고 제목·설명을 한 요소로 읽는다.

## 관련 정책
- 없음

## 제스처
해당 없음.

## 비고
문구는 화면이 넘긴다. 문구 정리는 이 프로젝트 범위 밖.

## Android 매핑
Composable `EmptyState(...)`.
