# [ARC-017] 자유 커스텀 태그 시스템 및 스마트 폴더 연계 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 아카이브 기록 편집, 필터 시트, 폴더 태그 탭, 플레이리스트 내보내기 | `Shared/Core/Domain/Archive`, `Shared/Features/ArchiveEditor`, `Shared/Features/Archive`, `Shared/Features/ArchiveFolder` | 2026-12-11 |

---

## 1. 정책 개요
기존의 13개 고정된 프리셋 장르(`PredefinedGenre`) 선택 제한을 폐지하고, 세부 장르·레이블·무드·상황 등 사용자가 원하는 어떠한 문자열이든 `#` 접두어를 기반으로 자유롭게 등록하고 관리할 수 있는 **무제한 커스텀 해시태그 체계**를 규정합니다.
이와 연계하여 보관함 메인 화면에서 태그별 원터치 가로 스크롤 필터링을 지원하고, 기존에 예약되어 있던 `FolderType.custom` 스마트 폴더를 활성화하여 태그별 자동 집계 및 **Spotify 플레이리스트 원클릭 내보내기(Export)**를 연동합니다.

---

## 2. 태그 입력 및 데이터 규격 (Tagging Rules)

| 규격 ID | 규칙 항목 | 세부 내용 및 제약 기준 | 시스템 동작 / 기본값 |
| :--- | :--- | :--- | :--- |
| **[ARC-017-A]** | **자유 태그 입력과 정규화** | 기록 편집 화면에서 태그를 추가·삭제한다. 이미 쓴 태그는 칩으로 보이고, 탭하면 바로 단다. 정규화: 앞에 `#`를 붙여 저장(입력한 `#`는 하나로 합침), 공백은 지우고 한글·영문·숫자·`_`만 남김, `#` 뺀 길이 최대 **20자**, 정리 후 비면 추가하지 않음. 영문 대소문자만 다른 태그는 같은 태그로 보고 처음 쓴 표기를 유지 | 기록 하나의 태그 수는 제한하지 않음 |
| **[ARC-017-B]** | **즉시 보관 시 미니 태그 팝오버** | *(보류, 2026-12-11)* 크레이트 하트 저장([MAP-002](../MAP/MAP-002-subgenre-crate-listening-and-archiving.md))은 태그 없이 저장하고, 태그는 기록 편집 화면에서 단다 | — |
| **[ARC-017-C]** | **태그 필터** | 보관함 메인 화면에는 태그 칩을 두지 않는다([ARC-009](./ARC-009-multi-genre-filter-and-condition.md)). **필터 시트**에서 태그를 고르며, 여러 개 고르면 **모두 가진 기록만(AND)** 남긴다. 장르·체크([ARC-022](./ARC-022-my-checklist.md)) 조건과도 AND로 묶는다 | 예: `#새벽`과 `#드라이브`를 고르면 둘 다 달린 기록만 |
| **[ARC-017-D]** | **태그 폴더** | 폴더 화면에 **태그** 탭을 두고 태그마다 폴더 하나를 자동으로 만든다. 기록 수가 많은 순, 같으면 이름순. 폴더 상세는 그 태그가 달린 기록이며, 내보내기는 다른 폴더와 같은 폴더 상세 기능([ARC-011](./ARC-011-spotify-exclusive-playlist-export.md))을 쓴다 | 어느 기록에도 없는 태그는 폴더와 필터에서 사라짐 |

---

## 3. 데이터 구조

1. **저장 형태**: 기록(`ArchiveItem`)의 `tags` 문자열 목록(`#이름`)으로 저장한다. 세부장르는 `genreIDs`로 따로 둔다([ARC-015](./ARC-015-predefined-genres-metadata-scope.md)).
2. **태그 목록**: 별도 태그 저장소를 두지 않고 기록들의 `tags`에서 모은다. 한 기록에서 태그를 빼도 다른 기록에 남아 있으면 목록에 남고, 어느 기록에도 없으면 사라진다.
3. **태그 관리**: 이름 바꾸기·합치기·전체에서 지우기는 **보류**(2026-12-11).

---

## 4. 예외 및 연관 정책
- **특수문자 및 길이 제한**: [ARC-017-A] 정규화 규칙을 따른다.
- **연관 정책 / 안건**:
  - [ARC-015: 13종 기본 추천 장르 및 메타데이터 범위](./ARC-015-predefined-genres-metadata-scope.md) (커스텀 태그로 전면 확장 및 흡수)
  - [ARC-016: 전역 무충돌 원터치 보관 제스처](./ARC-016-no-collision-one-touch-bookmark.md) (미니 태그 팝오버 연계)
  - [ARC-018: 보관함 클라이언트-서버 동기화](./ARC-018-archive-client-server-sync.md) (태그 목록 서버 동기화)
  - [ADR-0005: 커스텀 태깅 및 무충돌 원터치 보관 아키텍처](../../adr/ADR-0005-custom-tags-and-no-collision-bookmark.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 정규화·중복·집계: `Shared/Core/Domain/Archive/Sources/Entities/ArchiveTag.swift`
- 필터(AND): `Shared/Core/Domain/Archive/Sources/Entities/ArchiveListFilter.swift` (`tags`, `togglingTag`)
- 태그 폴더: `Shared/Core/Domain/Archive/Sources/Entities/FolderType.swift` (`.tag`), `SmartFolders.tag`, `FetchSmartFoldersUseCaseImpl`, `FetchFolderContentsUseCaseImpl`
- 편집 화면: `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (태그 입력·추천), `FetchArchiveTagsUseCaseImpl`
- 필터 시트 태그 목록: `Shared/Features/Archive/Sources/ArchiveInteractor.swift`
- iOS: `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift`, `MusicSearch/Screens/Sources/Archive/ArchiveScreenView.swift` (`ArchiveFilterSheet`), `MusicSearch/Screens/Sources/Common/ScreenDisplay.swift` (`FolderTab.tag`)

### 검증 방법
- `swift test --filter "ArchiveTagTests|ArchiveListFilterTests|FetchSmartFoldersUseCaseTests|FetchFolderContentsUseCaseTests|FetchArchiveTagsUseCaseTests|ArchiveEditorInteractorTests|ArchiveInteractorTests"` (`Shared/`)
- `IOSScreens` 테스트(`ScreenDisplayTests`)

### 태그 분류 및 스마트 폴더 파이프라인
```mermaid
flowchart LR
    A[기록 편집 화면] -->|입력 · 추천 칩| B[태그 정규화<br/>ArchiveTag]
    B --> C[기록 tags 저장]
    C --> D[필터 시트 태그 AND]
    C --> E[폴더 태그 탭<br/>FolderType.tag]
    E --> F[폴더 상세 내보내기]
```

### 변경 이력
- `2026-12-15 태그 필터와 AND로 묶는 조건을 장르·곡 전개에서 장르·체크(ARC-022)로 정정`
- `2026-12-11 개편 구조에 맞게 정리: 편집 화면 입력·정규화 규칙 구체화(A), 미니 팝오버 보류(B), 다중 태그 AND(C), 폴더 태그 탭(D), TrackTag 엔티티·13종 장르 이전 문단 삭제, 태그 관리 보류 (#69)`
- `2026-12-07 ARC-017-C 태그 필터를 보관함 메인 칩 줄에서 필터 시트·내 태그 폴더로 이동 (#42)`
</details>
