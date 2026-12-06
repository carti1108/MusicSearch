# 2026-12-06 · Root 조립 (#41-c2)

> 요약: `AppRoot` 하나에서 7개 화면을 조립하고 연결했다. 플랫폼은 `AppEnvironment` 포트 묶음과 화면별 뷰 팩토리만 넘기고, 루트가 DataSource → Repository → UseCase를 만든다. 아카이브·장르 맵 두 탭, 아카이브 탭 위 폴더 쌓기, 기록 화면 모달, 장르 맵 → 아카이브 필터, 크레이트 → 미리 채운 기록, 저장 뒤 갱신을 붙였다.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- 41-c2 계획 승인("승인"). 결정 3건은 추천안대로: 저장 뒤 갱신은 화면 Interface의 `refresh()`, 아카이브 메인 검색 버튼은 아무 일도 하지 않음, 상태 저장·설정 탭·실제 플랫폼 포트 구현은 범위 밖.

## AI 산출물
- `App`: `AppEnvironment`(플랫폼 포트), `AppViewFactory`(7개 화면 팩토리), `AppRoot(viewFactory:environment:)`, `RootComponent`(모든 화면 Dependency), `RootInteractor`(리스너 → 화면 이동), `RootRouter`(탭·쌓기·모달·뒤로 가기·저장 뒤 갱신), `RootViewControllable`(`RootTab`, `RootSlot`), 크레이트 → `ArchiveEditorPrefill` 변환
- 화면 Interface: `ArchiveRouting`(`refresh`, `applyGenreFilter`), `ArchiveFolderRouting`·`ArchiveFolderDetailRouting`·`GenreMapRouting`(`refresh`)와 각 Router
- `Package.swift`: App이 모든 화면과 영역별 Data·Infrastructure를 의존
- 테스트 20건(화면 refresh·필터 5, App 15). 176건 → 196건
- ARC-004·007, MAP-001·002 근거 코드·검증 방법·이력, CHANGELOG

## 사람의 판단
- 갱신 방식은 저장소 변경 구독 대신 Router 계약의 `refresh()`로 정함.
- 보관함 내 검색은 화면이 없어 이번에도 연결하지 않음.

## 검증
- 화면 refresh·필터 테스트와 App 테스트 모두 RED(타입 없음으로 빌드 실패) 후 GREEN.
- macOS `swift test`, Linux Docker `swift:6.2` 모두 196건 통과. 아키텍처 린트 위반 0건.
- App 테스트는 실제 Builder·UseCase·DataSource에 가짜 포트(`InMemoryArchiveRepository`, `StubTransport` 등)를 넣은 통합 테스트다. 백엔드가 닿지 않으면 장르 맵은 내장 노드로 그린다.

## 검증하지 못한 것
- 실제 플랫폼 포트(SwiftData 저장소, URLSession 전송, Spotify 연동). iOS 쪽 작업에서 붙인다.
- 플랫폼 뷰의 탭 전환·시트 표시. 루트는 자리와 탭만 알린다.

## AI의 판단과 정정
- 폴더 화면과 폴더 상세의 `didSelectFolder`, 메인과 폴더 상세의 `didSelectItem`은 이름과 동작이 같아 루트에서 하나로 처리했다.
- 장르 맵 화면 내부 Router 프로토콜을 `GenreMapCrateRouting`으로 바꿔 공개 계약 `GenreMapRouting`과 이름이 겹치지 않게 했다.

## 근거 링크
- 이슈 #41, ARC-004, ARC-007, MAP-001, MAP-002, 브랜치 `feat/app-root`
