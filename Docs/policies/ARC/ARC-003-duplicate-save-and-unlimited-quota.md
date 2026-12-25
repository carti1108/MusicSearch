# [ARC-003] 같은 기록 중복 저장 방지 및 보관함 총 용량 무제한

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 아카이브 저장 경로 전체(기록 편집 화면, 곡·앨범 검색, 검색 결과 하트, 음악 인식 후보) | `Shared/Core/Domain/Archive`, `Shared/Features/ArchiveEditor`, `Shared/Features/Search`, `Shared/Features/MusicRecognition` | 2026-12-25 |

---

## 1. 정책 개요
아카이브에는 **같은 곡·앨범을 기록 하나로만** 둡니다. 이미 있는 기록을 다시 저장하려 하면 새 기록을 만들지 않고 **기존 기록을 엽니다**. 다시 들은 기록은 기존 기록의 들은 날·평점·메모를 고쳐 남깁니다. 보관함의 총 용량과 곡 수는 제한하지 않습니다.

---

## 2. 상세 규칙 및 기준
| 정책 항목 | 기준 | 비고 |
| :--- | :--- | :--- |
| **[ARC-003-A] 같은 기록** | **종류(곡·앨범) + 제목 + 아티스트**가 같으면 같은 기록이다. **곡은 앨범 이름까지** 같아야 같은 기록이다. 제목·아티스트·앨범 이름은 **대소문자와 공백을 무시**하고 비교한다. 앨범 이름 없이 남긴 곡은 앨범 이름이 없는 곡끼리만 같은 기록이다. 앨범은 제목 끝의 ` - Single`, ` - EP`도 떼고 비교한다([ARC-019](./ARC-019-album-track-archive-and-anchor.md)) | 같은 제목의 곡이라도 다른 앨범·라이브 앨범에 실린 곡은 다른 기록. 곡 "Alison"과 앨범 "Alison"은 다른 기록. 미리듣기 곡 찾기(COM-009-H)는 이 기준과 별개로 제목·아티스트로 찾는다 |
| **[ARC-003-B] 검색에서 고를 때** | 곡·앨범 검색 결과 행이나 음악 인식 후보([SRC-013](../SRC/SRC-013-music-recognition.md))를 눌렀을 때 같은 기록이 있으면 **새 기록 시트 대신 그 기록의 편집 화면**을 연다 | 없으면 지금처럼 미리 채운 새 기록 시트 |
| **[ARC-003-C] 저장할 때** | 저장을 누른 순간 **다른 기록과 같은 기록**이 되면(직접 입력, 제목·아티스트를 고친 경우) 저장하지 않고 안내 창을 띄운다. 문구 `이미 아카이브에 있어요`, 버튼 **[기존 기록 열기]**(그 기록 편집 화면으로 바꿈) / **[취소]**(편집 화면에 남음) | 편집 중인 기록 자신과 같은 것은 중복이 아니다 |
| **[ARC-003-D] 하트(검색 결과)** | 이미 같은 기록이 있으면 **처음부터 채운 하트**로 보이고, 누르면 지우지 않고 **그 기록의 편집 화면**을 연다. 이 화면에서 방금 하트로 저장한 기록은 다시 누르면 지운다. **검색 결과 하트**: 곡·앨범 행 오른쪽의 하트 버튼. 빈 하트를 누르면 기록 시트 없이 바로 저장한다. 제목·아티스트·앨범·커버는 검색 결과 그대로, 세부장르는 장르 제안([REC-001-E](../REC/REC-001-recommendation-engine.md)) 결과, 그 밖의 값은 [ARC-002](./ARC-002-default-metadata-values.md) 기본값 | 제안이 없거나 실패하면 장르 필수([ARC-001](./ARC-001-new-track-input-validation.md))를 지키려고 바로 저장하지 않고 미리 채운 새 기록 시트를 연다. 행 자체를 누르면 B를 따른다. 저장·삭제 실패 시 하트를 그대로 둔다(실패 문구 없음). 하트로 바로 저장하면 토스트 `아카이브에 담았어요`, 다시 눌러 지우면 `아카이브에서 뺐어요`(기존 기록 편집 화면을 여는 경우는 토스트 없음) |
| **[ARC-003-E] 이미 쌓인 중복 기록** | 그대로 둔다. 같은 기록이 여러 개면 **들은 날이 가장 최근인 기록**을 연다(같으면 먼저 찾은 것) | 합치기 도구는 두지 않는다 |
| **보관함 총 용량** | **무제한 (No Quota)** | 단말 로컬 저장소 허용 한도까지 제한 없이 영구 보관 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 같은 곡을 다시 기록하려는 모든 경로(검색 고르기, 음악 인식 후보 고르기, 하트, 직접 입력 저장)는 결국 기존 기록 편집 화면으로 모인다.
- 기존 기록을 열면 그 기록의 값이 그대로 보이고, 사용자가 들은 날·평점·메모를 고쳐 저장한다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 저장소는 계속 ID 중복만 막는다(`duplicateID`). 같은 기록 검사는 저장 유스케이스와 화면 흐름에서 한다.
- **연관 정책 / 안건**:
- [OQ-ARC-001: 동일 곡 중복 저장 허용 검토](../open-questions.md#oq-arc-001-동일-곡-중복-저장-무제한-허용-arc-003) (해소)
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)
- [ARC-002: 기본값](./ARC-002-default-metadata-values.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 같은 기록 열쇠·색인(A, E): `Shared/Core/Domain/Archive/Sources/Entities/ArchiveRecordIndex.swift` (`ArchiveRecordKey`, `ArchiveRecordIndex.existing(_:excluding:)`), `UseCases/FetchArchiveRecordIndexUseCase.swift`
- 저장할 때(C): `UseCases/SaveArchiveItemUseCaseImpl.swift`가 `ArchiveSaveError.duplicate(기존 기록)`을 던짐 → `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` 안내 창, [기존 기록 열기]는 그 기록 수정으로 바꿈. 문구 `ArchiveEditorAlert.duplicate`
- 검색(B, D): `Shared/Features/Search/Sources/SearchInteractor.swift` (`select`, `toggleHeart`, `markSavedResults`), 검색 결과 → 기록 값 `Shared/Core/Domain/Search/Sources/Entities/ArchiveItemDraft+Catalog.swift`, 화면 `MusicSearch/Screens/Sources/Search/SearchScreenView.swift` `resultRow`
- 음악 인식 후보(B): `Shared/Features/MusicRecognition/Sources/MusicRecognitionInteractor.swift` (`select`)
- 기존 기록 열기 연결: `Shared/App/Sources/Root/RootInteractor.swift` `didSelectExistingRecord`, 저장 뒤 검색 하트 갱신 `RootRouter.refreshAfterSave`
- 저장소: `Shared/Core/Data/Archive/Sources/ArchiveRepositoryImpl.swift` (기기 저장소 오류를 `ArchiveRepositoryError`로 바꿈: 같은 ID `duplicateID`, 저장소가 받지 않는 ID `invalidID`, 없는 ID `itemNotFound`, 읽기·쓰기 실패 `storageFailed`)
- iOS 저장(#43): `MusicSearch/Platform/Sources/Archive/ArchiveLocalDataSourceImpl.swift` (ID는 UUID만 받음). 개수 제한 없음
- 앨범 제목 접미사 떼기(#80), 곡의 앨범 이름 비교: `ArchiveRecordIndex.swift`의 `ArchiveRecordKey.init`, 검색 결과 곡의 앨범 이름 `ArchiveItemDraft+Catalog.swift` `ArchiveRecordKey(track:)`

### 주요 값 및 원문 표현식
- `이미 아카이브에 있어요`, `기존 기록 열기`, `취소`
- 하트 토스트: `아카이브에 담았어요`, `아카이브에서 뺐어요`

### 검증 방법
- Shared: `ArchiveRecordIndexTests`(대소문자·공백 무시, 종류 구분, 최근 들은 기록, 자신 제외), `SaveArchiveItemUseCaseTests`(새 기록·수정 중 중복 오류), `ArchiveEditorInteractorTests`(중복 안내, 기존 기록 열기, 취소), `SearchInteractorTests`(고르면 기존 기록, 채운 하트, 바로 저장, 제안 없으면 새 기록, 다시 누르면 삭제, 새로 고침), `RootRoutingTests`(검색에서 기존 기록 수정 화면, 저장 뒤 검색 하트)
- `Shared/Core/Data/Archive/Tests/ArchiveRepositoryImplTests`: 기기 저장소 오류를 도메인 오류로 바꿈
- `MusicSearch/Platform/Tests/Archive/ArchiveLocalDataSourceImplTests`: 중복 ID, UUID가 아닌 ID, 수정·삭제의 없는 ID, 쓸 수 없는 저장소
- `ArchiveRecordIndexTests`: 접미사가 붙은 앨범을 접미사 없는 이름으로 찾음, 곡은 떼지 않음 (#80). 곡은 앨범 이름이 다르면 다른 기록, 앨범 이름 대소문자·공백 무시

### 변경 이력
- `2026-12-26 저장소 규칙이 iOS에서 Shared Data로 옮겨져 근거 코드·검증 방법 갱신 (규칙 변경 없음)`
- `2026-12-25 음악 인식 후보에서 고를 때도 ARC-003-B 적용 (#116)`
- `2026-12-16 검색 결과 하트 저장·삭제 토스트 문구 추가 (#105)`
- `2026-12-15 곡의 같은 기록 판단에 앨범 이름 추가: 다른 앨범·라이브 앨범의 같은 제목 곡은 다른 기록. 미리듣기 기준 비고를 COM-009-H로 바로잡음`
- `2026-12-15 크레이트 삭제로 적용 범위·ARC-003-D에서 크레이트 하트 제외, 검색 결과 하트만 남김`
- `2026-12-15 같은 기록 비교에서 앨범 제목 끝의 ' - Single', ' - EP'를 뗌 (#80)`
- `2026-12-12 같은 곡 중복 저장 허용 → 같은 기록(종류+제목+아티스트) 하나만 두고 기존 기록 열기로 개정. 검색 결과 하트 바로 저장 추가, OQ-ARC-001 해소 (#71)`
- `2026-12-07 iOS 셸 SwiftData 저장소 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
