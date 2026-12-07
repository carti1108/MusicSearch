# [ARC-019] 앨범-트랙 연결 아카이빙 및 기준점(Anchor) 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 아카이브 도메인·저장소·기록 화면 (`ArchiveItem`, `ArchiveEditor`) | `Shared/Core`, `Features/Archive`, `Features/TrackSearch` | 2026-12-07 |

---

## 1. 정책 개요
단독 곡 위주였던 보관함을 **곡(`track`)과 앨범(`album`)이 공존하고 연결되는 아카이브**로 확장하며, 각 세부장르에서 사용자의 취향 뼈대가 되는 대표작을 **기준점(`Anchor`)** 으로 지정하는 규칙과 초기 빈 상태(Cold Start) 정책을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 및 제약 |
| :--- | :--- |
| **지원 단위 (`kind`)** | `track` (단독 곡) 및 `album` (앨범) 모두 지원 |
| **앨범-트랙 연결** | 앨범을 아카이브할 때 수록곡 중 유독 인상 깊은 곡을 **하이라이트 트랙**으로 지정·연결할 수 있다(`albumId` 참조 또는 앨범 내 하이라이트 목록). 단독 곡 아카이브도 병행 |
| **기준점 (`isAnchor`)** | 아카이브한 곡·앨범에 `isAnchor: Bool` (기본값 `false`) 지정 가능. 기준점으로 지정된 항목은 해당 세부장르의 대표 기준작으로 2D 취향 지도([MAP-001](../MAP/MAP-001-2d-spatial-genre-map.md))에 우선 노출. 세부장르당 복수 지정 허용 |
| **앱 중심축 (홈 탭)** | 아카이브가 앱의 최우선 홈 탭으로 진입한다 |
| **초기 빈 상태 (Cold Start)** | 아카이브 0건 상태에서는 자동 추천을 띄우지 않고, 사용자가 직접 좋아하는 곡·앨범을 검색해 심는 흐름을 기본으로 한다. 외부 앱 라이브러리 가져오기는 추후 선택 기능으로 둔다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 아카이브 목록에서 `전체 / 앨범 / 곡 / ★ 기준점` 필터를 전환할 수 있습니다.
- 앨범 카드를 펼치면 감상 메모, 별점, 확정된 세부장르 칩, 하이라이트 트랙 목록이 함께 표시됩니다.
- 세부장르 칩을 탭하면 2D 취향 지도([MAP-001](../MAP/MAP-001-2d-spatial-genre-map.md))의 해당 좌표로 즉시 이동합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 기존 `ArchivedTrack` 단독 저장 데이터는 마이그레이션 시 `kind = .track`, `isAnchor = false`로 무손실 변환됩니다.
- **연관 정책 / 안건**:
  - [ARC-015: 다계층 세부장르 체계 및 메타데이터 범위](./ARC-015-predefined-genres-metadata-scope.md)
  - [MAP-001: 2D 공간 타이포그래피 장르 맵](../MAP/MAP-001-2d-spatial-genre-map.md)
  - [ADR-0015: 곡·앨범 연결 아카이브 모델 및 0원 2단 재생](../../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 도메인(`Shared/Core/Domain/Archive/Sources/`): `Entities/ArchiveItem.swift` (`ArchiveItem`, `tracks(linkedTo:)`, `anchors(inGenre:)`), `Entities/ArchiveFilter.swift`, `UseCases/FetchSmartFoldersUseCaseImpl.swift`, `UseCases/FetchFolderContentsUseCaseImpl.swift`, `Interfaces/Repositories/ArchiveRepository.swift` (#38)
- (구현 예정) iOS 저장소·마이그레이션 `Features/Archive` (#43)
- 목록 필터 화면 로직: `Shared/Features/Archive/Sources/ArchiveInteractor.swift`, `Shared/Core/Domain/Archive/Sources/Entities/ArchiveListFilter.swift` (전체·앨범·곡·기준점) (#41)
- 기록 화면: `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (앨범 수록곡을 하이라이트 후보로, 기준점 토글), `Shared/Core/Domain/Search/Sources/UseCases/FetchAlbumTracksUseCase.swift` (#41)
- iOS 저장(#43): `MusicSearch/Platform/Sources/Archive/ArchiveSchemaV1.swift`(기존 `SDArchivedTrack`), `ArchiveSchemaV2.swift`(`kind`·`tags`·`isAnchor`·`albumID`·`highlightTrackTitles`·`artworkURL` 추가, 가벼운 이전), `ArchiveRecord+ArchiveItem.swift`(무손실 변환), `ArchiveModelContainer.swift`
- iOS 화면(#43): `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift` (앨범 기록의 하이라이트 곡 토글, 기준점 토글)

### 주요 값 및 원문 표현식
- `kind: track | album, isAnchor 기본값 false, 세부장르당 복수 기준점 허용, Cold Start 직접 심기 기본`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests`: `ArchiveItemTests`(앨범-곡 연결, 기준점 복수, 기존 필드 수용), `ArchiveFilterTests`, `InMemoryArchiveRepositoryTests`. `MusicSearch/Platform/Tests/Archive/ArchiveMigrationTests`(V1 기록 → V2 곡·기준점 아님으로 무손실), `ArchiveRepositoryImplTests`(모든 필드 왕복) (#43)
- `Shared/Features/Archive/Tests/ArchiveInteractorTests`: 종류 필터 적용

- `Shared ArchiveEditorInteractorTests`: 앨범 선택 시 수록곡 후보, 하이라이트 넣기·빼기

### 비고
- `기존 ArchivedTrack 단독 모델에서 확장`

### 변경 이력
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-12-07 iOS SwiftData V2 스키마·이전·무손실 변환 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-12-03 신설: 곡·앨범 연결 아카이빙, 기준점(Anchor), 홈 탭 승격 및 Cold Start 규칙 수립 (ADR-0015)`
- `2026-12-04 구현 근거 코드 갱신: Shared/Core ArchiveItem 모델·필터·저장소 포트 (#38)`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
- `2026-12-06 구현 근거 코드·검증 방법 추가: Shared 기록 화면 앨범 하이라이트 (#41)`
</details>
