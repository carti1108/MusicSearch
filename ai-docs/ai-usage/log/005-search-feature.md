# 2026-12-05 · Search 피처 RIB 로직 (#41-a)

> 요약: 외부 곡·앨범 검색 화면의 Interactor를 carti-RIBs-Swift 0.4.0의 상태·액션 뷰 계약으로 만들었다. 500ms 디바운스와 0건·실패 안내 문구(ARC-010)를 테스트로 고정했다. 플랫폼 뷰와 Root 조립은 넣지 않았다.

## 사용 도구
- Claude Code (Claude Fable 5.2)

## 요청
- #41을 Search → Archive → GenreMap 세 PR로 나누는 계획 승인("승인"). 도중에 "carti-RIBs는 이제 0.4.0이야".

## AI 산출물
- `SharedDomain`: `Sleeper` 포트. `SharedInfrastructure`: `TaskSleeper`
- `SharedSearchDomain`: `CatalogSearchResult`, `SearchCatalogUseCase` + `Impl`(검색어 앞뒤 공백 제거, 공백뿐이면 카탈로그 미호출)
- 화면 타깃 `Features/Search/Feature/{Interface,Sources,Testing,Tests}`: `SearchViewState`, `SearchViewAction`, `SearchViewContract`(`StateViewContract` 별칭), `SearchViewFactory`, `SearchDependency`, `SearchListener`, `SearchBuildable`, `SearchBuilder`, `SearchInteractor`
- `SharedTesting`: `ManualSleeper`, `TestParentRouter`, `runCurrent`(carti-RIBs-Swift TodoModular 샘플의 테스트 지원 코드를 옮김)
- `Package.swift`: carti-RIBs-Swift 하한 0.4.0, 피처의 화면 타깃 묶음(`screens`)
- 테스트 12건(유스케이스 4, Interactor 8), ARC-010 구현 근거 코드·검증 방법·이력

## 사람의 판단
- carti-RIBs-Swift가 0.4.0이 됐다고 알려 줌. AI가 `Package.resolved`는 이미 0.4.0이고 하한만 0.3.1임을 확인하고, ADR-0048 뷰 계약을 계획에 반영.
- 유스케이스 규칙(프로토콜 + `Impl`, `execute` 하나)과 기존 iOS 구조를 따르는 폴더 배치는 #40에서 정한 대로.

## 검증
- RED(구현 타깃 없음으로 빌드 실패) 후 GREEN.
- macOS `swift test` 66건, Linux Docker `swift:6.2` 66건 통과. 아키텍처 린트 위반 0건.

## 검증하지 못한 것
- 실제 화면과 실제 iTunes 호출에 붙인 동작. 플랫폼 뷰는 #43 이후에 생긴다.
- Root RIB에 Search를 붙이는 조립. 탭 구성이 정해지지 않아 넣지 않았다.

## AI의 오류와 정정
- 가짜 뷰를 `final class FakeSearchView: SearchViewContract`로 썼는데 Swift 6.2(Linux)는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못한다. macOS(6.4)에서만 통과했다. `StateViewContract`로 적고 연관 타입을 추론시키도록 고쳤다.
- 계획에 넣었던 앨범 수록곡 조회 유스케이스는 만들지 않았다. 쓰는 화면이 41-b(기록 추가)라 그때 만든다.

## 근거 링크
- 이슈 #41, ARC-010, carti-RIBs-Swift ADR-0048, 브랜치 `feat/search-feature`
