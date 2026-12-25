# 1차 화면 명세 (Taste Atlas)

> 상태: 확정 (2026-12-07, #42) · 와이어프레임: [wireframes/taste-atlas-v3.html](wireframes/taste-atlas-v3.html)

화면마다 보이는 상태, 사용자 동작, 그 동작이 닿는 `Shared` 코드를 적는다. 상태는 `…ViewState`, 동작은 `…ViewAction`(`Shared/Features/<화면>/Interface/Sources/`)이다. 플랫폼 뷰(iOS·Android)는 이 표를 보고 그린다. 규칙과 문구의 근거는 `Docs/policies/`이며 정책 번호를 함께 적는다.

화면 하나만 mock 데이터로 띄워 보려면 iOS Example 앱을 쓴다: `SharedFeatureArchiveEditorExample`, `SharedFeatureSearchExample` 스킴(`MusicSearch/Screens/Examples/`). 네트워크 없이 Shared Testing 대역으로 돈다.

## 탭과 화면 이동

탭은 **아카이브 · 지도 · 설정** 3개다(결정 1, 2026-12-14 #59에서 설정 탭 추가). 곡·앨범 검색은 탭이 아니다.

```mermaid
flowchart LR
    subgraph 아카이브탭
        A["① 아카이브 홈"] -->|▦| F["①-2 스마트 폴더"] --> D["①-3 폴더 상세"]
    end
    subgraph 지도탭
        M["③ 2D 지도"] -->|"내 영역 탭"| MS["④ 내 영역 시트"]
        M -->|"미개척 탭"| US["⑤ 미개척 시트"]
    end
    subgraph 설정탭
        S["설정 (SET-001·002)"] -->|"내 체크리스트"| CL["내 체크리스트 시트 (ARC-022)"]
    end
    A -->|"＋"| Q["② 곡·앨범 검색 (쌓기)"]
    Q -->|"곡·앨범 선택 / 직접 입력"| E["②-1 기록 시트 (모달)"]
    Q -->|마이크| R["②-2 음악 인식 (쌓기)"] -->|"곡 후보 선택"| E
    D -->|항목| E
    A -->|항목| E
    MS -->|기록 탭| E
    MS & US & E -->|여기서 디깅| G["②-3 디깅 (쌓기)"]
    G -->|"크레이트"| C["②-4 크레이트 (쌓기)"]
    A -->|"크레이트 버튼"| C
    C -->|여기서 디깅| G
    C -->|기록하기| E
```

| 루트 자리(`RootSlot`) | 화면 |
|---|---|
| `.tab(.archive)` | ① 아카이브 홈 |
| `.tab(.genreMap)` | ③ 2D 지도 (④·⑤는 지도 화면 안의 시트) |
| `.stack(.archive)` | ①-2 스마트 폴더, ①-3 폴더 상세, ② 곡·앨범 검색, ②-2 음악 인식 |
| `.stack(보이는 탭)` | ②-3 디깅, ②-4 크레이트 (DIG-003-K) |
| `.modal` | ②-1 기록 시트 |

## ① 아카이브 홈 — `Archive`

| 상태 | 표시 |
|---|---|
| `totalCount`, `topGenreName` | 대시보드 (ARC-008) |
| `genreIDs` | 칩 줄. **세부장르만**, 자유 태그는 섞지 않음 (결정 5, ARC-009) |
| `filter` | 선택된 칩·정렬, 필터 시트 값 (ARC-009) |
| `items` | 기록 목록. 0건이면 "첫 기록 추가하기" 안내 |
| `crateCount` | 상단 크레이트 버튼의 배지. 0곡이면 없고 100곡부터 `99+` (DIG-004-J) |

| 동작 | `ArchiveViewAction` | 결과 |
|---|---|---|
| 화면 진입 | `.appeared` | 목록·대시보드 로드 |
| ＋ | `.addTapped` | ② 곡·앨범 검색 (아카이브 탭 위에 쌓기) |
| ⌕ | `.searchTapped` | 보관함 내 검색 (ARC-010) — **미구현** |
| ▦ | `.foldersTapped` | ①-2 스마트 폴더 |
| 크레이트 | `.crateTapped` | ②-4 크레이트 (아카이브 탭 위에 쌓기, DIG-004-J) |
| 항목 탭 | `.itemTapped(id:)` | ②-1 수정 시트 (ARC-004) |
| 앨범 카드의 세부장르 칩 | 없음 | ③ 지도의 해당 좌표로 이동 (ARC-019) — **미구현** |
| 스와이프 삭제 | `.deleteTapped(id:)` | 삭제 (ARC-005) |
| 칩·필터 시트 | `.filterChanged(_:)` | 목록 다시 거름. 체크 칩은 내 체크리스트 항목(AND, 결정 6, ARC-022) |

## ①-2 스마트 폴더 — `ArchiveFolder`

| 상태 | 표시 |
|---|---|
| `folders` (`SmartFolders`) | 장르별 · 청취 연도별 · 내 태그 탭의 폴더 타일. 장르별은 **세부장르 기준, 표시 이름** (결정 7, ARC-006) |

| 동작 | `ArchiveFolderViewAction` | 결과 |
|---|---|---|
| 화면 진입 | `.appeared` | 폴더 로드 |
| 폴더 탭 | `.folderTapped(_:)` | ①-3 폴더 상세 |
| 닫기 | `.closeTapped` | 홈으로 |

## ①-3 폴더 상세 — `ArchiveFolderDetail`

| 상태 | 표시 |
|---|---|
| `title` | 폴더 이름 |
| `folders` / `items` | 연도 폴더면 하위 월 폴더, 아니면 항목 목록 (ARC-007) |
| `export` | 대기 / 진행(`n/m`) / 완료 (ARC-012~014) |
| `alert` | 연동 필요, 완료("성공: n곡, 실패: m곡") |
| `shareText` | 목록 공유로 보낼 글. 있으면 내보내기 메뉴에 `목록 공유`를 둔다 (ARC-011) |

| 동작 | `ArchiveFolderDetailViewAction` | 결과 |
|---|---|---|
| 화면 진입 | `.appeared` | 내용 로드 |
| 하위 폴더 탭 | `.folderTapped(_:)` | 하위 폴더 상세 |
| 항목 탭 | `.itemTapped(id:)` | ②-1 수정 시트 |
| 내보내기 → Spotify | `.exportTapped` | 계정 확인 후 플레이리스트 생성 |
| 내보내기 → 목록 공유 | — | 화면이 `shareText`를 시스템 공유 시트로 보냄 |
| 알럿 확인 / 취소 | `.alertConfirmed` / `.alertCancelled` | 로그인 후 내보내기, 또는 닫기 |
| 닫기 | `.closeTapped` | 내보내기 중이면 취소 후 닫기 |

## ② 곡·앨범 검색 — `Search` (아카이브 탭 위에 쌓기)

탭이 아니다 (결정 1). 홈 ＋로 아카이브 탭 위에 쌓는다. 곡·앨범을 고르면 그 작품으로 채운 ②-1 기록 시트가, "직접 입력"을 누르면 빈 기록 시트가 뜬다. 기록 시트를 저장하거나 닫으면 이 화면으로 돌아와 이어서 기록할 수 있다. 시트 안에 검색을 두지 않는 이유는 HIG의 "시트는 한 번에 하나", "모달 안에 하위 계층을 만들지 않는다"이다 (2026-12-07 변경).

| 상태 | 표시 |
|---|---|
| `query`, `isLoading` | 검색창, 로딩 (SRH 정책) |
| `tracks`, `albums` | 곡·앨범 결과 |
| `notice` | 결과 없음·오류 안내 |
| `canRecognizeMusic` | 검색창 오른쪽 마이크 버튼. 인식기가 없는 플랫폼에서는 숨긴다 (SRC-013) |

| 동작 | `SearchViewAction` | 결과 |
|---|---|---|
| 곡·앨범 고르기 | `.trackTapped(id:)` / `.albumTapped(id:)` | 그 작품으로 채운 ②-1 기록 시트. 세부장르 제안, 앨범이면 수록곡 |
| 마이크 | `.recognizeMusicTapped` | ②-2 음악 인식 (이 화면 위에 쌓기) |
| 직접 입력 | `.manualEntryTapped` | 빈 ②-1 기록 시트 |
| 뒤로 | `.closeTapped` | 홈으로 |

| 동작 | `SearchViewAction` | 결과 |
|---|---|---|
| 입력 | `.queryChanged(_:)` | 디바운스 후 검색 |
| 곡·앨범 선택 | `.trackTapped(id:)` / `.albumTapped(id:)` | 검색을 닫고 ②-1에 값 채움, 장르 제안 호출 |
| ▶ 미리듣기, 롱프레스 | 없음 | 30초 미리듣기 — **미구현** (플랫폼 뷰 몫인지 결정 필요) |

## ②-1 기록 시트 — `ArchiveEditor` (모달)

| 상태 | 표시 |
|---|---|
| `screenTitle` | 새 기록 / 기록 수정 |
| `draft` | 제목·아티스트·평점·체크·기준점·샘플 원곡·날짜·메모 (ARC-002·003, DIG-007). 크레이트에서 온 기록은 발견 경로를 읽기 전용으로 (DIG-005-E) |
| `canDig` | `여기서 디깅` 버튼. 저장한 곡·앨범 기록에만 (DIG-003-A) |
| `genres` | 선택된 세부장르 칩. 서버 제안은 **미리 선택** (결정 3, ARC-015) |
| `genreQuery`, `genreCandidates` | 세부장르 직접 추가 |
| `albumTrackTitles` | 앨범일 때 하이라이트 곡 고르기 |
| `isSaveEnabled`, `isSaving`, `alert` | 저장 버튼, 진행, 오류 |

| 동작 | `ArchiveEditorViewAction` | 결과 |
|---|---|---|
| 진입 | `.appeared` | 수정이면 값 로드, 검색·크레이트에서 왔으면 미리 채움 |
| 필드 편집 | `.titleChanged` 외 `…Changed` | 초안 갱신 |
| 체크 | `.checkToggled(_:)` | 내 체크리스트 항목 칩, 누르면 켜고 끔 (결정 6, ARC-022) |
| 세부장르 | `.genreQueryChanged` / `.genreAdded` / `.genreRemoved` | 칩 추가·삭제 |
| 하이라이트 | `.highlightToggled(title:)` | 앨범 수록곡 선택 |
| 저장 | `.saveTapped` | 저장 후 시트 닫고 홈·폴더·지도 `refresh()`. 검색에서 열었으면 검색 화면에 남음 |
| 닫기 (✕·쓸어내리기) | `.closeTapped` | 바뀐 내용이 없으면 시트 닫기, 있으면 확인 창 (ARC-020) |
| 확인 창 | `.saveTapped` / `.discardConfirmed` / `.dismissConfirmationCancelled` | 저장 · 변경 내용 버리기 · 계속 편집 (ARC-020) |
| 여기서 디깅 | `.digTapped` | 시트를 닫고 ②-3 디깅. 바뀐 내용이 있으면 확인 창을 먼저 띄우고 `.digConfirmed(savesChanges:)` |

## ②-2 음악 인식 — `MusicRecognition` (검색 화면 위에 쌓기)

② 검색의 마이크 버튼으로 연다. 열리면 바로 듣는다 (SRC-013). 문구는 SRC-013 3절에 있다. Example 앱은 `SharedFeatureMusicRecognitionExample`(가짜 인식기).

| 상태 (`MusicRecognitionViewState`) | 표시 |
|---|---|
| `.ready` | 듣기 시작 버튼. 취소한 뒤에만 보인다 |
| `.listening` | 듣는 중, 취소 버튼. 최대 15초 |
| `.searching` | 인식한 곡, 취소 버튼 |
| `.found` | 인식한 곡, 곡 후보 목록, 다시 듣기 |
| `.failed` | 못 찾음 · 검색 0건 · 마이크 권한 거부 · 네트워크 실패 안내 |

| 동작 | `MusicRecognitionViewAction` | 결과 |
|---|---|---|
| 듣기 시작 / 다시 듣기 | `.listenTapped` | 처음부터 듣기 |
| 취소 | `.cancelTapped` | 멈추고 `.ready` |
| 다시 시도 | `.retryTapped` | 다시 듣기. 곡을 이미 알아냈으면 검색만 |
| 곡 후보 고르기 | `.trackTapped(id:)` | 그 곡으로 채운 ②-1 기록 시트. 같은 기록이 있으면 수정 시트 (ARC-003-B) |
| 설정 열기 | — | 화면이 iOS 설정 앱을 연다 |
| 뒤로 | `.closeTapped` | 듣기를 멈추고 ②로 |

## ②-3 디깅 — `Digging` (아카이브 탭 위에 쌓기)

②-1 기록 시트의 `여기서 디깅`, ②-4 크레이트의 곡, ③ 지도의 세부장르 시트에서 연다 (DIG-003, MAP-002). 문구는 DIG-003과 MAP-002의 2절에 있다. 지도에서 열면 단서 칩 없이 앨범 커버를 넘기고, 닫으면 지도 탭으로 돌아간다. Example 앱은 `SharedFeatureDiggingExample`(가짜 카탈로그).

| 상태 | 표시 |
|---|---|
| `originTitle`, `originArtist` | 출발점 한 줄. 지도에서 열면 `장르 지도`, 화면 제목은 장르 이름 |
| `content` | 발매 찾는 중 · 실패 · 발매 후보 목록 · 단서 칩과 결과 |
| `coverID` | 지도에서 열었을 때 가운데 커버. 들추면 아래에 제목·수록곡 (MAP-002-C) |
| `crateTrackIDs`, `addingTrackIDs` | 담은 곡은 ＋ 대신 체크, 담는 중에는 눌리지 않음 |
| `preview` | 듣는 곡의 진행 시간 (COM-009-N) |
| `addFailureCount`, `previewUnavailableCount` | 토스트 |

| 동작 | `DiggingViewAction` | 결과 |
|---|---|---|
| 발매 후보 고르기 | `.releaseCandidateTapped(id:)` | 기록에 연결하고 단서로 (DIG-006-D) |
| 단서 고르기 | `.clueTapped(_:)` | 다른 앨범은 무작위 순서, 샘플 원곡은 곡 검색 결과 |
| 발매 누르기 | `.releaseTapped(id:)` | 수록곡 펼치기·접기 (DIG-003-H). 커버는 들추기·가리기, 옆 커버면 가운데로 (MAP-002-C) |
| 커버 넘기기 | `.coverCentered(id:)` | 듣던 곡을 멈추고 가운데 커버를 바꿈 (MAP-002-C) |
| 곡 누르기 | `.previewTapped(trackID:)` | 30초 미리듣기 시작·정지 |
| ＋ | `.addToCrateTapped(trackID:)` | 발견 경로와 함께 크레이트에 담기 (DIG-004, DIG-005) |
| 다시 시도 | `.linkRetryTapped` / `.clueRetryTapped` / `.releaseRetryTapped(id:)` | 실패한 조회만 다시 |
| 크레이트 | `.crateTapped` | ②-4 크레이트 (이 화면 위에 쌓기) |
| 뒤로 | `.closeTapped` | 재생을 멈추고 이전 화면으로 |

## ②-4 크레이트 — `Crate` (디깅 화면이나 아카이브 홈 위에 쌓기)

디깅하다 담은 곡 (DIG-004). Example 앱은 `SharedFeatureCrateExample`.

| 상태 | 표시 |
|---|---|
| `content` | 로딩 · 실패 · 담은 곡(최근 순). 곡마다 발견 경로, 이미 기록한 곡은 "기록됨" |
| `preview` | 듣는 곡의 진행 시간 (COM-009-N) |
| `removeFailureCount`, `previewUnavailableCount` | 토스트 |

| 동작 | `CrateViewAction` | 결과 |
|---|---|---|
| 곡 누르기 | `.previewTapped(id:)` | 30초 미리듣기 시작·정지 |
| 기록하기 | `.recordTapped(id:)` | 그 곡으로 채운 ②-1 기록 시트. 저장하면 크레이트에서 빠짐 |
| 여기서 디깅 | `.digTapped(id:)` | 그 곡에서 시작하는 ②-3 디깅 |
| 빼기 | `.removeTapped(id:)` | 크레이트에서 빼기 |
| 다시 시도 | `.retryTapped` | 다시 읽기 |
| 뒤로 | `.closeTapped` | 재생을 멈추고 이전 화면(②-3 또는 ①)으로 |

## ③ 2D 지도 — `GenreMap`

| 상태 | 표시 |
|---|---|
| `scope` | 가까운 / 먼 토글 |
| `genres` (`ClassifiedGenre`) | 내 영역·인접·미개척 3단계 (MAP-001). 내 영역 글자는 **기록 1건 / 2~4건 / 5건 이상** 세 단계, 기준점이 있으면 굵게 (결정 2) |
| `guide` | 빈 지도 안내 (⑦) |
| `isLoading`, `errorMessage` | 로딩, 서버 실패 시 내장 번들로 그리고 안내 |
| `sheet` | `.mine` ④ / `.unexplored` ⑤ |

| 동작 | `GenreMapViewAction` | 결과 |
|---|---|---|
| 진입 / 재시도 | `.appeared` / `.retryTapped` | 맵 로드 |
| 범위 토글 | `.scopeChanged(_:)` | 가까운·먼 장르 |
| 장르 탭 | `.genreTapped(id:)` | 내 영역이면 ④, 아니면 ⑤ |
| 시트 닫기 | `.sheetDismissed` | 시트 닫기 |
| ④ 기록 탭 | `.archiveItemTapped(id:)` | ②-1 수정 시트 (MAP-001) |
| ④·⑤ 여기서 디깅 | `.digTapped` | 시트를 닫고 그 장르로 ②-3 디깅 (MAP-002-A) |
| ⑦ 첫 기록 추가하기 | 없음 | ②-1 새 기록 시트 — **미구현** |

## 후속 작업 (코드와 와이어프레임의 차이)

| 항목 | 현재 코드 | 필요한 변경 | 관련 |
|---|---|---|---|
| 장르 폴더 이름 | 세부장르 ID(`$0.key`)를 제목으로 씀 | 표시 이름으로 | 결정 7, ARC-006 |
| 설정 진입 | 루트에 자리 없음 | 세 번째 탭 '설정' (#59) | 결정 1, SET-001·002 |
| 체크 입력 | 곡 전개 토글 3개(입력 보류) | 설정의 내 체크리스트 + 기록 시트·필터 체크 칩 | 결정 6, ARC-022 |
| 보관함 내 검색 | `.searchTapped` 처리 없음 | 검색 화면 또는 홈 안 검색 | ARC-010 |
| 카드 칩 → 지도 | 아카이브 → 지도 좌표 이동 경로 없음 | 리스너·루트·지도 포커스 연결 | ARC-019 |
| 빈 지도 버튼 | 지도 → 기록 시트 경로 없음 | 리스너·루트 연결 | ⑦ |
| 미리듣기 | `SearchViewAction`에 재생 동작 없음 | 플랫폼 뷰 몫인지 결정 | ② |
