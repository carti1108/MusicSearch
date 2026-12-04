# 2026-12-04 · 2D 장르 맵 3단계 위계 판정 (#39)

> 요약: `Shared/Core`에 맵 노드 타입 `GenreMapNode`와 MAP-001 위계 판정(`GenreMapTiers`), 보기 범위(`MapScope`)를 구현했다. macOS·Linux에서 테스트 32건(새 7건) 통과.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- #39 계획 승인("승인").

## AI 산출물
- `GenreMapNode`: 백엔드 `GenreMapNode`와 같은 필드
- `GenreTier`: `.mine(itemCount:anchorCount:)`, `.adjacentUnexplored(connectedMineIDs:)`, `.distant`
- `GenreMapTiers.classify(nodes:items:)`(지도 순서 유지, `isArchiveEmpty`), `tier(of:)`, `visibleGenres(in:)`
- 테스트 7건, MAP-001 구현 근거 코드·비고·이력, CHANGELOG

## 사람의 판단
- AI가 백엔드 `neighborIds`가 대칭이 아님을 찾아 판정 방향을 물었고, 사람이 정책 문장 그대로 한 방향으로 정함.
- 아카이브 0건이면 전부 인접 미개척으로 판정하는 안을 승인.

## 검증
- RED(타입 없음 컴파일 실패) 후 GREEN.
- macOS `swift test` 32건, Linux Docker `swift:6.2` 32건 통과.

## 근거 링크
- 이슈 #39, MAP-001, 브랜치 `feat/genre-map-tiers`
