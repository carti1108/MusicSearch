# 2026-12-26 · 로컬 저장소의 Data 계층 정리

> 요약: 모듈 구조 감사의 개선 5번을 구현했다. 아카이브·크레이트의 `RepositoryImpl`을 iOS Platform에서 `SharedArchiveData`로 옮기고, iOS는 SwiftData LocalDataSource만 맡게 했다. 저장 엔진의 오류는 도메인 오류로만 나온다. 경계 검사가 iOS 운영 코드의 `Testing`·`XCTest` import를 통과시키던 빈틈도 막았다.

## 사용 도구
- Claude Code (Claude Opus 5.6), Orca 작업 지시

## 요청
- 감사 보고서의 개선 순서 5번과 Wave 1에서 남은 경계 검사 보완을 TDD로 구현하고 로컬 커밋만 남긴다. 6번(ViewState의 Entity)은 건드리지 않는다. push와 PR은 하지 않는다.

## AI 산출물
- Shared Data: `ArchiveLocalDataSource`·`CrateLocalDataSource` 프로토콜, `ArchiveItemRecordDTO`·`CrateItemRecordDTO`와 도메인 변환, `LocalDataSourceError`, `ArchiveRepositoryImpl`·`CrateRepositoryImpl`
- Shared Domain: 두 Repository 프로토콜을 `throws(ArchiveRepositoryError)`·`throws(CrateRepositoryError)`로 바꾸고 `invalidID`·`storageFailed`를 더함. 도메인 밖의 오류를 던지면 컴파일되지 않는다
- iOS Platform: `ArchiveLocalDataSourceImpl`·`CrateLocalDataSourceImpl`(`@ModelActor`). SwiftData 오류는 원인을 로그로 남기고 `storageFailed`로 바꿈. `ArchiveStoreError`·`CrateStoreError`는 없앰
- 조립: `AppEnvironment`가 Repository 대신 LocalDataSource를 받고, `RootComponent`가 `RepositoryImpl` → `UseCaseImpl`을 만듦
- 대역: `SharedArchiveTesting`의 `InMemoryArchiveLocalDataSource`·`InMemoryCrateLocalDataSource`. 이를 위해 영역 `Testing`이 자기 `Data`를 의존함
- 경계 검사: `Testing`·`XCTest`는 테스트 폴더에서만, 앱 운영 코드의 테스트 대역은 `MockArchiveSeed.swift`에서만 허용. 회귀 케이스 43건 추가
- 문서: README, ARC-003·ARC-019·ARC-022·DIG-004·DIG-005·DIG-007의 근거 코드(규칙 변경 없음)

## 사람의 판단
- LocalDataSource·DTO를 Data에 두고 RepositoryImpl을 옮기는 방향, 도메인 오류로 통일하는 것, 조립 순서, 6번을 빼는 범위는 작업 지시에서 정했다.
- 작업 지시가 예로 든 `ArchiveError`·`CrateError` 대신 이미 있던 `ArchiveRepositoryError`·`CrateRepositoryError`에 경우를 더한 것은 AI가 정했다.

## 검증
- 경계 검사는 막지 못하던 21건, Repository는 새 테스트 23건, SwiftData LocalDataSource는 빈 목록을 기대하는 2건을 뺀 나머지가 빈 구현에서 실패하는 것을 먼저 확인한 뒤 구현했다. 조립은 새 포트 이름이 없어 컴파일되지 않는 것까지만 확인했다.
- 저장소 이전 테스트(`ArchiveMigrationTests`)는 기대값을 바꾸지 않고 LocalDataSource → Repository를 거쳐 통과했다.
- Shared `swift test` 659건, `IOSPlatform` 70건, `IOSScreens` 123건, `MusicSearch` 1건 통과. Example을 포함한 워크스페이스 전체 테스트 빌드 성공. 경계 검사 위반 0건, 검사 테스트 130건 통과. `tuist inspect dependencies --only implicit` 문제 없음.

## 검증하지 못한 것
- Linux의 Swift 6.2 빌드는 확인하지 못했다. CI에서 확인한다.
- 실제 기기 저장소로 앱을 띄운 확인은 하지 않았다. 저장 스키마(V4)는 바뀌지 않았다.

## 발견 사항
- 저장에 실패한 기록이 `ModelContext`에 남아 다음 조회에 보였다. 다시 저장하면 앞서 실패한 기록까지 함께 저장될 수 있었다. 옮기기 전부터 있던 결함으로, 읽기 전용 저장소 테스트로 재현한 뒤 실패하면 되돌리게 고쳤다.

## 근거 링크
- [ADR-0016](../../../Docs/adr/ADR-0016-carti-ribs-swift-multiplatform-stack-and-slim-backend.md), [ADR-0019](../../../Docs/adr/ADR-0019-shared-microfeature-clean-architecture-layout.md), ARC-003, ARC-019, DIG-004. 앞 단계는 [016](016-module-boundary-cleanup.md)(PR #135). 연결된 이슈 없음
