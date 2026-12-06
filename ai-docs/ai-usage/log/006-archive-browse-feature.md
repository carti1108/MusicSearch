# 2026-12-05 · 아카이브 둘러보기 RIB 로직 (#41-b1)

> 요약: 기존 iOS의 TCA 리듀서 `ArchiveFeature`·`ArchiveFolderFeature`·`ArchiveFolderDetailFeature`를 Shared의 RIB Interactor 3개로 옮겼다. 기존 테스트 시나리오를 새 테스트 형식으로 옮기고 필터·삭제 실패·내보내기 흐름을 더했다. 기록 시트(`AddArchiveFeature`)는 41-b2로 나눴다.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- 41-b를 41-b1(목록·폴더·폴더 상세)과 41-b2(기록 시트)로 나누는 계획 승인("승인").

## AI 산출물
- `SharedArchiveDomain`: `ArchiveOverview`(최신순, 총 건수, 최빈 장르), `ArchiveListFilter`(종류·장르 AND·곡 전개 평가), `FetchArchiveOverviewUseCase`·`DeleteArchiveItemUseCase` + `Impl`, 내보내기 모델(`ExportProgress`, `ExportFailure`, `ExportError`)과 포트(`ExportPlaylistUseCase`, `CheckMusicAuthorizationUseCase`, `AuthorizeMusicUseCase`), `SmartFolders` 공개 생성자
- 화면 타깃: `Features/Archive/{ArchiveMain, ArchiveFolder, ArchiveFolderDetail}/{Interface,Sources,Testing,Tests}`
- 테스트 대역: `FakeExportPlaylistUseCase`, `StubCheckMusicAuthorizationUseCase`, `StubAuthorizeMusicUseCase`, 화면별 가짜 뷰·팩토리·리스너·의존성
- 테스트 36건(도메인 11, 메인 9, 폴더 3, 폴더 상세 13)
- ARC-005·006·007·008·009·011·012·013·014·019 구현 근거 코드·검증 방법·이력

## 사람의 판단
- 41-b를 둘로 나눔. 보관함 내 검색(300ms)과 Root 조립은 범위에서 뺌.

## 검증
- RED(도메인 Impl 없음, 화면 구현 타깃 비어 있음으로 빌드 실패) 후 GREEN.
- macOS `swift test`, Linux Docker `swift:6.2` 모두 104건 통과. 아키텍처 린트 위반 0건.

## 검증하지 못한 것
- 실제 Spotify 내보내기와 로그인. 포트만 두었고 구현은 #43.
- 화면 사이 이동(메인 → 폴더 → 폴더 상세, 추가·수정 시트). 각 RIB은 리스너로 알리기만 하고 붙이는 쪽은 Root 조립(41-c)에서 정한다.

## AI의 판단과 정정
- 최빈 장르 동률 규칙이 정책에 없어 장르 ID 이름순으로 정하고 ARC-008 비고에 해석으로 적었다. 기존 코드는 사전 순회 순서에 따라 결과가 달라졌다.
- 삭제 직후 최빈 장르도 다시 세도록 했다(ARC-008 "즉각 갱신"). 기존 코드는 총 건수만 갱신했다.
- 기존 코드처럼 내보내기 중 치명적 오류(`fatalError`)가 와도 성공·실패 건수 알럿을 띄운다. OQ-ARC-005가 미결이라 동작을 바꾸지 않았다.
- 빈 아카이브의 첫 상태가 기본값과 같아 화면에 한 번도 그려지지 않는 문제를 테스트가 잡았다. 처음 불러온 결과는 항상 그리도록 고쳤다.

## 근거 링크
- 이슈 #41, ARC-005~009, ARC-011~014, ARC-019, OQ-ARC-005, 브랜치 `feat/archive-feature`
