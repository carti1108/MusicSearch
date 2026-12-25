# [ARC-019] 앨범-트랙 연결 아카이빙 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 아카이브 도메인·저장소·기록 화면 (`ArchiveItem`, `ArchiveEditor`) | `Shared/Core`, `Features/Archive`, `Features/TrackSearch` | 2026-12-25 |

---

## 1. 정책 개요
단독 곡 위주였던 보관함을 **곡(`track`)과 앨범(`album`)이 공존하고 연결되는 아카이브**로 확장하고, 초기 빈 상태(Cold Start) 정책을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 및 제약 |
| :--- | :--- |
| **지원 단위 (`kind`)** | `track` (단독 곡) 및 `album` (앨범) 모두 지원 |
| **앨범-트랙 연결** | 앨범을 아카이브할 때 수록곡 중 유독 인상 깊은 곡을 **하이라이트 트랙**으로 지정·연결할 수 있다(`albumId` 참조 또는 앨범 내 하이라이트 목록). 단독 곡 아카이브도 병행 |
| **발매 형태 (`releaseType`)** | 앨범 기록에만 둔다. 값은 `싱글 / EP / 정규` 중 하나이거나 비어 있다. 곡 기록에는 두지 않는다 |
| **발매 형태 자동 추정** | 검색에서 앨범을 고르면 채운다. ① 앨범 이름이 ` - Single`로 끝나면 싱글, ` - EP`로 끝나면 EP ② 접미사가 없으면 수록곡 수로 정한다: 1–3곡 싱글, 4–6곡 EP, 7곡 이상 정규 ③ 곡 수도 없으면 비워 둔다. 직접 입력한 앨범은 비어 있는 채로 시작한다 |
| **앨범 이름 접미사** | 검색에서 채울 때 앨범 이름 끝의 ` - Single`, ` - EP`를 떼고 저장한다 |
| **앱 중심축 (홈 탭)** | 아카이브가 앱의 최우선 홈 탭으로 진입한다 |
| **초기 빈 상태 (Cold Start)** | 아카이브 0건 상태에서는 자동 추천을 띄우지 않고, 사용자가 직접 좋아하는 곡·앨범을 검색해 심는 흐름을 기본으로 한다. 외부 앱 라이브러리 가져오기는 추후 선택 기능으로 둔다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 아카이브 필터 시트에서 `전체 / 앨범 / 곡`을 전환할 수 있습니다([ARC-009](./ARC-009-multi-genre-filter-and-condition.md)).
- 앨범 기록 시트에서 발매 형태 `싱글 / EP / 정규`를 고르거나, 고른 것을 다시 눌러 비울 수 있습니다.
- 앨범 카드를 펼치면 감상 메모, 별점, 확정된 세부장르 칩, 하이라이트 트랙 목록이 함께 표시됩니다.
- 세부장르 칩을 탭하면 2D 취향 지도([MAP-001](../MAP/MAP-001-2d-spatial-genre-map.md))의 해당 좌표로 즉시 이동합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 기존 `ArchivedTrack` 단독 저장 데이터는 마이그레이션 시 `kind = .track`으로 무손실 변환됩니다. 이전에 저장된 기준점(`isAnchor`) 값은 읽지 않으며 기록 자체는 그대로입니다. 발매 형태가 생기기 전의 앨범 기록은 형태가 비어 있는 채로 옮겨지고, 이름은 바꾸지 않습니다(접미사가 남아 있을 수 있음). 이전에 자동으로 들어간 값(`정규`, `album` 등)은 읽지 않습니다.
- **연관 정책 / 안건**:
  - [ARC-015: 다계층 세부장르 체계 및 메타데이터 범위](./ARC-015-predefined-genres-metadata-scope.md)
  - [MAP-001: 2D 공간 타이포그래피 장르 맵](../MAP/MAP-001-2d-spatial-genre-map.md)
  - [ADR-0015: 곡·앨범 연결 아카이브 모델 및 0원 2단 재생](../../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 도메인(`Shared/Core/Domain/Archive/Sources/`): `Entities/ArchiveItem.swift` (`ArchiveItem`, `tracks(linkedTo:)`), `Entities/ArchiveFilter.swift`, `UseCases/FetchSmartFoldersUseCaseImpl.swift`, `UseCases/FetchFolderContentsUseCaseImpl.swift`, `Interfaces/Repositories/ArchiveRepository.swift` (#38)
- (구현 예정) iOS 저장소·마이그레이션 `Features/Archive` (#43)
- 목록 필터 화면 로직: `Shared/Features/Archive/Sources/ArchiveInteractor.swift`, `Shared/Core/Domain/Archive/Sources/Entities/ArchiveListFilter.swift` (전체·앨범·곡) (#41)
- 기록 화면: `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (앨범 수록곡을 하이라이트 후보로), `Shared/Core/Domain/Search/Sources/UseCases/FetchAlbumTracksUseCase.swift` (#41)
- iOS 저장(#43): `MusicSearch/Platform/Sources/Archive/ArchiveSchemaV1.swift`(기존 `SDArchivedTrack`), `ArchiveSchemaV2.swift`(`kind`·`tags`·`isAnchor`·`albumID`·`highlightTrackTitles`·`artworkURL` 추가, 가벼운 이전. `isAnchor`는 2026-12-08부터 읽지 않음), `ArchiveLocalDataSourceImpl.swift`, `ArchiveRecord+DTO.swift`(저장 모델 ↔ DTO), `ArchiveModelContainer.swift`
- 저장 기록 ↔ 도메인 무손실 변환: `Shared/Core/Data/Archive/Sources/DTO/ArchiveItemRecordDTO+Domain.swift`, `ArchiveRepositoryImpl.swift`
- iOS 화면(#43): `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift` (앨범 기록의 하이라이트 곡 토글)
- 발매 형태(#80): `Shared/Core/Domain/Archive/Sources/Entities/ReleaseType.swift`(추정 규칙, 접미사 떼기, `ArchiveItem.releaseType`), `ArchiveItemDraft.swift`(`releaseType`, 앨범일 때만 `albumType`에 저장), `Shared/Core/Domain/Search/Sources/Entities/ArchiveItemDraft+Catalog.swift`(검색에서 채울 때 추정·접미사 떼기), `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift`(`releaseTypeTapped`), `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift`(형태 칩). 저장은 기존 SwiftData `albumType` 열을 그대로 쓴다
- iOS 저장 V4(#118): `MusicSearch/Platform/Sources/Archive/ArchiveSchemaV4.swift`(샘플 원곡 DIG-007, 발견 경로 DIG-005, 크레이트 모델 DIG-004 추가), `ArchiveMigrationPlan.swift`(V1 → V4 이전 단계, V3 → V4는 가벼운 이전)

### 주요 값 및 원문 표현식
- `kind: track | album, Cold Start 직접 심기 기본`
- `발매 형태 저장 값 single / ep / full. 이 셋이 아닌 값은 비어 있는 것으로 읽는다`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests`: `ArchiveItemTests`(앨범-곡 연결, 기존 필드 수용), `ArchiveFilterTests`, `InMemoryArchiveRepositoryTests`. `MusicSearch/Platform/Tests/Archive/ArchiveMigrationTests`(V1 기록 → 곡으로 무손실, V3 앨범 기록 → V4 무손실), `ArchiveLocalDataSourceImplTests`(모든 필드 왕복) (#43). `Shared/Core/Data/Archive/Tests/ArchiveRepositoryImplTests`(DTO ↔ 도메인 변환)
- `Shared/Features/Archive/Tests/ArchiveInteractorTests`: 종류 필터 적용
- 발매 형태(#80): `ReleaseTypeTests`(접미사 우선, 곡 수 경계 3·4·6·7, 예전 값은 비어 있음), `ArchiveItemDraftTests`(앨범일 때만 저장), `Shared/Core/Domain/Search/Tests/ArchiveItemDraftCatalogTests`, `ArchiveEditorInteractorTests`(고르기·다시 눌러 비우기·곡 기록은 무시)

- `Shared ArchiveEditorInteractorTests`: 앨범 선택 시 수록곡 후보, 하이라이트 넣기·빼기

### 비고
- `기존 ArchivedTrack 단독 모델에서 확장`

### 변경 이력
- `2026-12-26 도메인 변환이 iOS에서 Shared Data로 옮겨져 근거 코드·검증 방법 갱신 (규칙 변경 없음)`
- `2026-12-25 iOS SwiftData V4 스키마·이전 근거 코드·검증 방법 추가 (규칙 변경 없음, #118)`
- `2026-12-15 앨범 발매 형태(싱글·EP·정규) 추가: 이름 접미사·곡 수로 자동 추정, 기록 시트에서 고치기, 검색에서 채울 때 이름 접미사 떼기 (#80)`
- `2026-12-08 종류 필터를 홈 칩 줄에서 필터 시트로 옮김 (ARC-009)`
- `2026-12-08 기준점(Anchor) 폐지: 지정 토글·★ 필터 삭제, 세부장르 대표작은 MAP-001에서 자동 선정`
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-12-07 iOS SwiftData V2 스키마·이전·무손실 변환 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-12-03 신설: 곡·앨범 연결 아카이빙, 기준점(Anchor), 홈 탭 승격 및 Cold Start 규칙 수립 (ADR-0015)`
- `2026-12-04 구현 근거 코드 갱신: Shared/Core ArchiveItem 모델·필터·저장소 포트 (#38)`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
- `2026-12-06 구현 근거 코드·검증 방법 추가: Shared 기록 화면 앨범 하이라이트 (#41)`
</details>
