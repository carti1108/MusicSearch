# 2026-12-07 · iOS 플랫폼 포트와 SwiftData 이전 (#43-a)

> 요약: Tuist에 Shared 패키지를 연결하고 새 프로젝트 `MusicSearch/Platform`(`IOSPlatform`)에 Shared 포트의 iOS 구현을 만들었다. SwiftData는 기존 저장 구조를 V1로, 곡·앨범 연결 필드를 더한 구조를 V2로 두고 가벼운 이전으로 옮긴다. 화면과 앱 진입점은 아직 바꾸지 않았다(43-b).

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- #43 계획 승인("추천안대로 승인"). 포트는 별도 Platform 프로젝트, 지도 탭은 준비 중 화면, 설정 ⚙는 숨기고 후속 이슈, 옛 탭은 진입점 교체 때 사라짐, 43-a(데이터) → 43-b(화면) 순서.

## AI 산출물
- Tuist: `Tuist/Package.swift`에 `.package(path: "../Shared")`, `Workspace.swift`에 `MusicSearch/Platform`
- `IOSPlatform` (Swift 6 언어 모드)
  - `Archive/`: `ArchiveSchemaV1`(기존 `SDArchivedTrack` 그대로), `ArchiveSchemaV2`(`kind`·`tags`·`isAnchor`·`albumID`·`highlightTrackTitles`·`artworkURL` 기본값과 함께 추가), `ArchiveMigrationPlan`, `ArchiveModelContainer`, `ArchiveRecord+ArchiveItem`(변환), `ArchiveRepositoryImpl`(`@ModelActor`)
  - `Network/HTTPTransportImpl` (URLSession, 응답은 상태와 무관하게 돌려주고 받지 못하면 `unreachable`·`cancelled`)
  - `GenreMap/GenreMapCacheImpl` (Caches 폴더 JSON)
  - `Time/`: `ArchiveCalendarImpl`, `ArchiveItemIDGeneratorImpl`(UUID), `DeviceRegion`
  - `Music/`: `ExportPlaylistUseCaseImpl`(기존 내보내기 흐름을 `ArchiveItem`으로), `CheckMusicAuthorizationUseCaseImpl`, `SpotifyAuthorizeMusicUseCaseImpl`, `MusicAppPreferenceImpl`
- 테스트 30건(`IOSPlatformTests`)
- 정책 근거 코드·검증 방법: ARC-003·011·019, MAP-001, SET-002, CHANGELOG

## 사람의 판단
- 결정 4건과 순서는 AI 추천안을 그대로 승인.

## 검증
- 저장소·이전 테스트와 나머지 포트 테스트 모두 RED(타입 없음으로 빌드 실패) 후 GREEN.
- `xcodebuild test -scheme IOSPlatform` 30건 통과(iPhone 17 Pro 시뮬레이터, 헤드리스). 기존 앱 스킴 `MusicSearch` 빌드 성공. 아키텍처 린트 위반 0건.
- 이전 테스트는 임시 파일에 V1 컨테이너로 기록을 쓰고 V2 컨테이너로 다시 열어 모든 필드를 비교한다.

## 검증하지 못한 것
- 실제 기기·시뮬레이터에 쌓인 기존 저장소의 이전. 진입점을 바꾸는 43-b에서 사용자가 확인한다. V1 정의가 기존 `SDArchivedTrack`과 다르면 이전이 실패하므로 V1은 고치지 않는다.
- 실제 Spotify·백엔드 연결. 어댑터는 가짜 서비스로만 검증했다.
- 내장 장르 맵 번들. 좌표를 만드는 데이터가 저장소에 없어 `bundledGenreMapNodes`는 #44에서 붙인다.

## AI의 판단과 정정
- iOS 저장소 ID는 UUID라서, UUID가 아닌 ID는 저장하지 않고 `ArchiveStoreError.invalidID`를 던지게 했다.
- 기존 MSDomain에 같은 이름(`AuthorizeMusicUseCaseImpl`, `AuthorizeMusicUseCase`)이 있어 빌드가 모호성 오류로 실패했다. 로그인 구현을 `SpotifyAuthorizeMusicUseCaseImpl`로 바꾸고 채택 프로토콜을 모듈 이름으로 한정했다.

## 근거 링크
- 이슈 #43, ARC-003, ARC-011, ARC-019, MAP-001, SET-002, ADR-0016, 브랜치 `feat/ios-platform`
