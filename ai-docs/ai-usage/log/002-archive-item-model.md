# 2026-12-04 · 곡·앨범 연결 아카이브 도메인 모델 (#38)

> 요약: `Shared/Core`에 Foundation 없는 `ArchiveItem`(곡·앨범, 기준점, 앨범-곡 연결), 필터, 스마트 폴더 분류, 저장소 포트를 만들고 `SharedCoreTesting`(메모리 저장소, 고정 시차 달력)을 추가했다. macOS·Linux에서 테스트 25건 통과.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- #38 계획 승인 후 "38진행해".

## AI 산출물
- `ArchiveItem`, `ArchiveItemID`, `Timestamp`, `ArchiveKind`, `TrackProgression`: 기존 `ArchivedTrack` 필드를 모두 담고 `kind`·`isAnchor`·`albumID`·`highlightTrackTitles`·`tags`·`artworkURL` 추가
- `ArchiveFilter`(전체/앨범/곡/★), `tracks(linkedTo:)`, `anchors(inGenre:)`
- `CivilDate`(일수↔날짜 순수 계산, 일요일 시작 주차)와 `ArchiveCalendar` 프로토콜: 시간대 변환만 플랫폼이 맡음
- `ArchiveFolders`: 기존 `ArchiveFolderFeature`의 최상위 폴더 생성과 `ArchiveRepository+FolderContents`의 연·월·주 분류를 옮김. 폴더 키를 문자열에서 정수로 바꿈
- `ArchiveRepository` 포트(`fetchItems`/`add`/`update`/`delete`, `ArchiveRepositoryError`)
- 테스트 19건 추가(Core), ARC-019 구현 근거 코드·CHANGELOG 갱신, #38·#43 범위 조정 댓글

## 사람의 판단
- `ArchivedTrack` → `ArchiveItem` 변환 테스트를 #43으로 옮기는 안, 곡 전개 평가 필드 유지(와이어프레임 결정 6 보류), 폴더 부제 "N 곡" 유지를 승인.
- 작업 중 UI에 Liquid Glass를 적극적으로 쓰겠다는 방향을 제시함(#38 범위 밖, 화면 이슈에서 반영).

## 검증
- 테스트를 먼저 쓰고 타입이 없어 컴파일 실패를 확인(RED) 후 구현(GREEN).
- `CivilDate`의 요일·주차를 2025–2026년 730일 전부 Foundation 그레고리력(UTC, 일요일 시작)과 대조하는 테스트 포함.
- macOS `swift test`: 25건 통과. Linux Docker `swift:6.2`: 25건 통과.
- `Shared/` 소스에 `import Foundation` 없음(테스트만 대조용으로 사용).

## 검증하지 못한 것
- iOS 기기 시간대·달력 설정과의 일치는 플랫폼 `ArchiveCalendar` 구현(#43)에서 확인한다.

## 근거 링크
- 이슈 #38, ARC-019, ADR-0015·ADR-0016, 브랜치 `feat/archive-item-model`
