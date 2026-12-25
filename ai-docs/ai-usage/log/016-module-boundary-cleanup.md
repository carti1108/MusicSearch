# 2026-12-26 · 모듈 경계 정리

> 요약: 모듈 구조 감사에서 나온 개선 1~4번을 구현했다. import 경계 검사 스크립트와 CI를 넣고, 빠진 Example 2개를 만들고, `IOSAppEnvironment`를 앱으로 옮기고, 플레이리스트 내보내기 규칙과 설정 저장을 Shared Domain의 UseCase로 옮겼다.

## 사용 도구
- Claude Code (Claude Opus 5.6), Orca 작업 지시

## 요청
- 감사 보고서의 개선 순서 1~4번과 함께 발견한 낡은 주석을 TDD로 정리한다. 5번(Archive·Crate의 LocalDataSource·DTO 분리)과 6번(ViewState의 Entity)은 건드리지 않는다. push와 PR은 하지 않는다.

## AI 산출물
- 경계 검사: `Scripts/check-architecture.sh`(폴더별 import 허용 표), `Scripts/check-architecture-tests.sh`(막을 import와 허용할 import 74건), `shared.yml`의 `architecture` 작업. iOS 매니페스트 4개에 빠져 있던 의존성 71건(앱 코드 12, 테스트 59) 선언
- Example: `ArchiveFolderExample`, `ArchiveFolderDetailExample` 추가. `GenreMapExample`은 `IOSPlatform` 대신 테스트 대역과 묶음 `genre-map.json`을 씀
- 조립: `IOSAppEnvironment`와 테스트를 `MusicSearch/App`으로 이동, `MusicSearchTests` 타깃 추가, `IOSPlatform`의 `SharedAppRoot` 의존 제거
- 내보내기: Shared Domain의 `ExportPlaylistUseCaseImpl`과 `MusicPlaylistService` 프로토콜, iOS의 `SpotifyMusicPlaylistServiceImpl`
- 설정: 음악 앱·화면 모드의 읽기·저장 UseCase 4개. 설정 화면의 Dependency는 포트를 드러내지 않음
- 문서: README, `MusicCatalog`·`MusicAdapters` 주석, ARC-011·ARC-012·SET-002·SET-003의 근거 코드(규칙 변경 없음)

## 사람의 판단
- 개선 항목과 순서, 5·6번을 빼는 범위, Spotify 호출을 Domain 의존 프로토콜로 나누는 방향은 작업 지시에서 정했다.

## 검증
- 검사 스크립트, 내보내기 UseCase, Spotify 구현은 실패하는 테스트를 먼저 확인한 뒤 구현했다. 설정 UseCase는 타입이 없어 컴파일되지 않는 것까지만 확인했다.
- 경계 검사는 처음에 위반 3건(`IOSAppEnvironment`와 그 테스트, `GenreMapExample`)을 찾았고, 정리한 뒤 0건이다.
- Shared `swift test` 632건, `IOSPlatform` 66건, `IOSScreens` 123건, `MusicSearch` 1건 통과. 화면 Example 12개를 포함한 워크스페이스 전체 테스트 빌드 성공. `tuist inspect dependencies --only implicit` 문제 없음.

## 검증하지 못한 것
- GitHub Actions에서 `architecture` 작업이 도는 모습과 Linux의 awk에서 검사 스크립트가 도는지는 확인하지 못했다.
- 새 Example과 바꾼 Example의 화면은 시뮬레이터에서 사용자가 확인한다.

## AI의 오류와 정정
- 내보내기 취소 테스트를 처음에는 작업 순서를 잘못 가정해 써서 구현이 맞아도 실패했다. 스트림을 읽지 않고 버리는 경우로 다시 썼고, 취소 확인을 빼면 실패하는 것을 확인했다.
- 검사 규칙이 `MSInfrastructure`의 앱 코드에서 `MSTesting` import를 허용하고 있었다. 실패하는 경우를 추가한 뒤 테스트 폴더에서만 허용하게 고쳤다.
- `tuist inspect dependencies --only implicit`는 `IOSScreens`와 앱의 누락을 찾지 못했다. import 문과 `tuist graph`를 비교해 나머지를 찾았다.
- `SettingsExample`은 `main`에서 이미 컴파일되지 않았다(`appearancePreference` 누락). Example을 빌드하는 CI가 없어 드러나지 않았던 결함이라 함께 고쳤다.

## 근거 링크
- [ADR-0016](../../../Docs/adr/ADR-0016-carti-ribs-swift-multiplatform-stack-and-slim-backend.md), [ADR-0019](../../../Docs/adr/ADR-0019-shared-microfeature-clean-architecture-layout.md), ARC-011, ARC-012, SET-002, SET-003. 연결된 이슈·PR 없음
