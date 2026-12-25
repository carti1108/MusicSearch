# [MAP-002] 장르 지도에서 세부장르 디깅 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 장르 지도의 세부장르 시트, 장르 지도에서 연 디깅 화면 | `Shared/Features/{GenreMap,Digging}`, `Shared/App`, `Shared/Core/{Domain,Data}/Search`, `MusicSearch/Screens` | 2026-12-25 |

---

## 1. 정책 개요
장르 지도([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 고른 세부장르를 출발점으로 디깅([DIG-003](../DIG/DIG-003-clue-digging-flow.md))합니다. 레코드 상자를 넘기듯 앨범 커버를 먼저 보고, 눈에 띄는 커버를 들춰 듣고, 마음에 드는 곡을 크레이트([DIG-004](../DIG/DIG-004-crate.md))에 담습니다. 앱은 그 장르로 검색한 발매를 섞어서 보여 줄 뿐 점수를 매겨 추천하지 않습니다.

> 2026-12-12에 폐기했던 번호를 2026-12-25에 다시 정했다(#110). 앱이 대표 곡 20곡을 골라 주던 옛 규칙은 되살리지 않았다. 옛 내용은 맨 아래 접힌 칸에 있다.

---

## 2. 상세 규칙 및 기준
| 규격 ID | 항목 | 규칙 |
| :--- | :--- | :--- |
| **[MAP-002-A]** | **시작** | 세부장르 시트의 `여기서 디깅`을 누른다. 내 영역, 인접 미개척, 원거리 **모두** 누를 수 있다. 발매 연결([DIG-006](../DIG/DIG-006-release-linking.md))과 단서 고르기 없이 바로 그 장르의 발매를 찾는다 |
| **[MAP-002-B]** | **발매 찾기** | **세부장르 이름**으로 iTunes Search에서 앨범을 최대 **50장** 찾는다. **20장보다 적으면** 같은 이름으로 곡도 최대 50곡 찾아 그 곡이 실린 발매를 더한다(같은 발매는 한 번만). 앨범을 하나라도 찾았으면 곡 찾기에 실패해도 찾은 앨범을 보인다. 백엔드는 쓰지 않는다 |
| **[MAP-002-C]** | **커버 먼저** | 발매는 **앨범 커버만** 크게 보이고 옆으로 넘긴다. **가운데 커버를 누르면** 제목, 아티스트, 발매연도, 수록곡이 나오고, 다시 누르면 가려진다. 옆에 보이는 커버를 누르면 그 커버가 가운데로 온다. 들춘 커버는 넘겼다가 돌아와도 들춘 채로 둔다. 곡마다 30초 미리듣기([COM-009-N](../COM/COM-009-global-audio-preview.md))와 크레이트 담기가 있다 |
| **[MAP-002-D]** | **보이는 순서** | **무작위 순서**([DIG-003-D](../DIG/DIG-003-clue-digging-flow.md)). 추천 점수나 인기순으로 정렬하지 않는다. 화면을 닫을 때까지 다시 섞지 않는다 |
| **[MAP-002-E]** | **발견 경로** | 크레이트에 담으면 출발점은 `장르 지도`, 단서는 세부장르 이름으로 남긴다([DIG-005](../DIG/DIG-005-discovery-path.md)). 예: `장르 지도 → Shoegaze` |
| **[MAP-002-F]** | **돌아가기** | 디깅 화면은 **지도 탭 안에** 지도 위로 쌓인다. 탭은 옮기지 않으며, 닫으면 지도가 그대로 나와 다른 장르를 고를 수 있다. 디깅 화면에서 연 크레이트도 지도 탭에 쌓인다. 지도 탭에서 새로 디깅하면(세부장르, 시트의 기록 모두) **지도 탭의 기존 디깅·크레이트를 새 화면으로 바꾸고, 다른 탭의 디깅·크레이트는 유지한다**. 다른 탭에서 듣던 곡은 멈춘다([DIG-003-K](../DIG/DIG-003-clue-digging-flow.md), [COM-009-M](../COM/COM-009-global-audio-preview.md)). 크레이트에 담은 곡은 그대로 남는다 |
| **[MAP-002-G]** | **0건과 실패** | 0건은 오류가 아니라 빈 상태로 보인다. 다른 장르로 대신 채우지 않는다. 네트워크 실패와 요청 한도 초과는 [DIG-003-I](../DIG/DIG-003-clue-digging-flow.md)의 문구와 `다시 시도`를 보인다 |

### 화면 문구
| 상황 | 제목 | 설명 | 다시 시도 |
| :--- | :--- | :--- | :---: |
| 가려진 커버 아래 | `커버를 눌러 들춰 보세요` | — | — |
| 발매 0건 | `이 장르의 발매를 찾지 못했어요` | `다른 장르를 골라 보세요.` | — |

---

## 3. 사용자 인터랙션 및 시스템 동작
1. 지도에서 세부장르를 누르고 시트의 `여기서 디깅`을 누릅니다.
2. 시트가 닫히고 지도 위에 장르 이름이 제목인 화면이 쌓이며 커버가 나옵니다.
3. 커버를 넘기다가 궁금한 커버를 누르면 제목과 수록곡이 나옵니다.
4. 곡을 듣고 마음에 들면 크레이트에 담습니다.

- 다른 커버로 넘기거나 커버를 다시 가리면 듣던 곡을 멈춥니다([COM-009-M](../COM/COM-009-global-audio-preview.md)).
- VoiceOver는 들추기 전에 제목 대신 `앨범 커버, 50장 중 3번째`처럼 순서를 읽습니다.

---

## 4. 예외 및 연관 정책
- **검색 결과의 한계**: iTunes Search는 세부장르로 거르는 기능이 없어 이름을 검색어로 씁니다. 이름이 제목에만 들어간 다른 장르의 발매가 섞일 수 있고, 드문 장르는 0건일 수 있습니다.
- **연관 정책 / 안건**:
  - [MAP-001: 2D 공간 타이포그래피 장르 맵](./MAP-001-2d-spatial-genre-map.md)
  - [DIG-003: 단서 디깅](../DIG/DIG-003-clue-digging-flow.md), [DIG-004: 크레이트](../DIG/DIG-004-crate.md), [DIG-005: 발견 경로](../DIG/DIG-005-discovery-path.md)
  - [COM-009: 전역 음악 미리듣기](../COM/COM-009-global-audio-preview.md) — iTunes 요청 한도(60초 20회)를 같이 씀
  - [ADR-0015: 곡·앨범 연결 아카이브 모델 및 0원 2단 재생](../../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 시작(A): `MusicSearch/Screens/Sources/GenreMap/GenreMapSheetView.swift`의 버튼, `Shared/Features/GenreMap/Sources/GenreMapInteractor.swift`의 `digTapped`, `Shared/App/Sources/Root/RootInteractor.swift`의 `didRequestDigging(inGenre:)`
- 발매 찾기(B): `Shared/Core/Domain/Search/Sources/UseCases/FetchGenreReleasesUseCase.swift`, 포트 `Interfaces/Services/GenreReleaseCatalog.swift`, 구현 `Shared/Core/Data/Search/Sources/ITunesMusicCatalog.swift`. `RootComponent`의 `iTunesCatalog` 하나를 디깅·미리듣기와 같이 써서 요청 한도와 캐시도 공유한다
- 커버 넘기기(C·D·E·G): `Shared/Features/Digging/Sources/DiggingInteractor.swift` (`DiggingOrigin.genre`, `DiggingClue.genre`), 화면 `MusicSearch/Screens/Sources/Digging/GenreCoverScreen.swift`, 문구 `DiggingDisplay.swift`
- 돌아가기(F): `Shared/App/Sources/Root/RootRouter.swift`의 `routeToDigging`(보이는 탭 `visibleTab`의 스택에 쌓음), 지도 탭의 기존 화면 떼기 `detachDiggingScreens`. 탭별 스택은 `RootSlot.stack(RootTab)`과 `MusicSearch/Screens/Sources/Root/RootViewController.swift`

### 주요 값 및 원문 표현식
- `앨범 검색 최대 50장, 곡 검색을 더하는 기준 20장 미만, 곡 검색 최대 50곡`

### 검증 방법
- `FetchGenreReleasesUseCaseTests`: 20장 경계, 곡으로 보충, 겹치는 발매(앨범 결과 안의 중복 포함), 한쪽 실패
- `ITunesMusicCatalogTests`: 장르 이름으로 앨범·곡 검색 요청
- `DiggingInteractorTests`: 커버 먼저, 들추기·가리기, 옆 커버, 넘기면 정지, 담을 때 발견 경로, 0건, 실패와 다시 시도
- `GenreMapInteractorTests`(세 위계의 버튼), `DiggingRoutingTests`(시트를 닫고 지도 탭에 쌓기, 닫으면 지도 첫 화면, 이어서 다른 장르를 열면 지도 탭의 앞 화면을 바꿈, 다른 탭의 화면은 두고 재생만 멈춤), `RootViewControllerTests`(iOS 탭별 쌓기, 뒤로 제스처, 화면 바꾸기 전환)
- `DiggingDisplayTests`, `TrackPreviewDisplayTests`: 화면 문구와 발견 경로 글자
- 눈으로: `SharedFeatureDiggingExample` 앱의 `장르 지도에서 시작` 메뉴(가짜 카탈로그)

### 비고
- `한국 스토어 검색이 0건이면 미국 스토어에서 다시 찾는다(ARC-010). 이때 장르 하나를 여는 데 요청을 2~4번 쓴다`
- `커버 하나를 들출 때마다 수록곡을 한 번 조회한다. 한도를 넘으면 차례가 올 때까지 기다린다`

### 변경 이력
- `2026-12-25 디깅을 아카이브 탭이 아니라 지도 탭에 쌓고, 닫을 때 탭을 옮기지 않음. 새로 디깅하면 지도 탭의 화면만 바꾸고 다른 탭은 유지(F)`
- `2026-12-25 지도에서 새로 디깅하면 열려 있던 디깅·크레이트 화면을 닫음(F). 앨범 검색 결과 안의 중복도 거름(B) (#110)`
- `2026-12-25 개정: 폐기했던 번호를 세부장르 디깅으로 다시 정함. 백엔드 크레이트 대신 iTunes Search, 앨범 커버 먼저, 무작위 순서, 추천 없음. 곡이 적은 장르에서 몇 곡밖에 안 나오던 문제(#68)는 iTunes 검색으로 줄임 (#110)`
- `2026-12-12 폐기: 지도에서 곡을 추천하지 않기로 함(MAP-001). 가수가 적은 세부장르는 크레이트가 몇 곡밖에 안 나오던 문제(#68)도 함께 사라짐. 앱의 크레이트 진입을 뺐고, 크레이트 모듈과 백엔드 API는 별도로 지운다 (#78)`
- `2026-12-11 가운데 커버 롱프레스 재생 삭제(COM-009-A 폐기), 닫으면 정지·앱을 벗어나면 계속 재생 명시 (#45)`
- `2026-12-11 재생 중 곡을 넘기면 도착한 곡을 이어 재생, 30초가 끝나면 정지하고 진행 바를 처음으로 (#45)`
- `2026-12-12 이미 아카이브에 있는 곡은 채운 하트, 누르면 기존 기록 열기 (ARC-003-D, #71)`
- `2026-12-11 아카이브 편입을 기록 시트에서 하트 바로 저장(다시 누르면 삭제, ARC-002 기본값)으로 변경, 30초 청음은 컨트롤 바 재생 버튼 1탭 + 가운데 커버 롱프레스로 정리 (#45)`
- `2026-12-11 구현 근거 코드·검증 방법 갱신: 앨범 경로 제거, 기록한 곡 제외, iOS 크레이트 화면 (규칙 변경 없음, #45)`
- `2026-12-11 진입 경로를 하단 시트로 되돌리고, 기록 목록과 인접 근거는 크레이트 위쪽이 아니라 지도 시트에서 보임 (MAP-001, #45)`
- `2026-12-11 크레이트를 곡만 보이게 변경(앨범 표시·편입 제외, 응답의 대표 앨범은 쓰지 않음), 내 영역 크레이트는 곡으로 기록한 곡만 뺌 (#45)`
- `2026-12-10 지도 말풍선 진입 경로 추가, 내 영역 크레이트(기록한 작품 제외, 기록 건수·대표작 표시)와 미개척 크레이트 위쪽 연결 근거 추가 (#45)`
- `2026-12-06 Shared Root 조립 근거 코드·검증 방법 추가 (규칙 변경 없음, #41)`
- `2026-12-06 Shared 크레이트 화면·조회 유스케이스·기록 시트 미리 채우기 구현 근거 코드와 검증 방법 추가, 대상 모듈 경로를 Features/GenreCrate로 정정 (규칙 변경 없음, #41)`
- `2026-12-03 신설: 세부장르 크레이트 청음(30초 + 외부 앱) 및 아카이브 편입 규칙 수립 (ADR-0014, ADR-0015)`
</details>

<details>
<summary><b>옛 정책 (2026-12-03 ~ 2026-12-12, 효력 없음)</b></summary>

> 2026-12-12에 폐기한 내용이다. 백엔드 크레이트 API와 `GenreCrate` 모듈은 지웠다. 기록으로만 남긴다.

2D 장르 맵([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 선택한 세부장르의 대표 곡을 **크레이트(Crate)** 형태로 청음하고, 마음에 든 곡만 사용자의 아카이브([ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md))에 직접 편입하는 규칙을 정의합니다.


#### 상세 규칙 및 기준
| 항목 | 규칙 및 기준 |
| :--- | :--- |
| **크레이트 구성** | `GET /api/v1/genres/{genreId}/crate?app={musicApp}`로 해당 세부장르의 대표 곡 최대 **20건**(아티스트당 최대 **2건**, 인기도 감쇄 $\lambda=0.35$)을 조회해 **곡만** 보인다 ([REC-001-D](../REC/REC-001-recommendation-engine.md)). 응답의 대표 앨범은 앱에서 쓰지 않는다 |
| **인앱 30초 청음** | `COM-009`(iTunes Search API 30초 m4a 미리듣기, 무비용·무인증)를 사용한다. 크레이트 화면 아래 컨트롤 바의 **재생 버튼 1탭으로 재생/정지**한다. 롱프레스 재생은 없다(COM-009-A 폐기). 크레이트를 닫으면 정지하고, 앱을 벗어나면 계속 재생한다(COM-009-J) |
| **풀곡 감상 (외부 앱)** | 전곡 감상은 `SET-002`(고른 음악 앱: Spotify / Apple Music) 딥링크로 연결한다. 미리듣기 미지원 곡은 외부 검색 링크(음악 앱 또는 YouTube 검색)로 폴백한다 |
| **아카이브 편입** | 크레이트 화면의 **하트를 누르면 기록 시트 없이 곡 기록으로 바로 저장**한다. 제목·아티스트·앨범명은 크레이트 곡 그대로, 장르는 해당 세부장르([ARC-015](../ARC/ARC-015-predefined-genres-metadata-scope.md), [ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md)), 그 밖의 값은 [ARC-002](../ARC/ARC-002-default-metadata-values.md) 기본값(평점 3.0, 청취일 현재 등)이다. 같은 크레이트 화면에서 **하트를 다시 누르면 방금 저장한 기록을 지운다**. 이미 아카이브에 같은 기록([ARC-003-A](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md))이 있는 곡은 **처음부터 채운 하트**로 보이고, 누르면 지우지 않고 **그 기록의 편집 화면**을 연다([ARC-003-D](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md)). 저장한 곡은 화면을 닫을 때까지 크레이트에 남고, 다음에 열 때 "내 영역 크레이트" 규칙으로 빠진다. 저장 즉시 2D 맵에서 해당 세부장르가 **내 영역**으로 전환된다. 평점·메모는 아카이브에서 그 기록을 열어 고친다 |
| **진입 경로** | 지도의 세부장르 하단 시트([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 연다. 미개척은 **들어보기**, 내 영역은 **More** |
| **내 영역 크레이트** | 이미 아카이브에 **곡으로 기록한 곡**은 **크레이트에서 뺀다**(같은 결의 새 작품을 찾는 용도). 제목·아티스트가 같으면 같은 곡으로 본다. 앨범으로만 기록한 경우 그 수록곡은 빼지 않는다. 빼고 남은 것이 0건이면 빈 크레이트 문구를 쓴다. |
| **빈 크레이트 / 실패** | 해당 세부장르의 카탈로그 곡이 0건이면 백엔드는 `TRACKS_UNAVAILABLE`(502)을 반환하며([COM-008](../COM/COM-008-bff-api-error-response.md)), 대체 자동 추천을 넣지 않고 `해당 장르의 청음 가능한 곡이 아직 없습니다.`를 안내한다 |


#### 사용자 인터랙션 및 시스템 동작
- 단일 재생 배타성([COM-009-E](../COM/COM-009-global-audio-preview.md))을 유지해 다른 크레이트 항목을 탭하면 이전 재생이 즉시 정지됩니다.
- 시트를 닫거나 화면을 이탈하면 재생 중인 미리듣기가 자동으로 정지됩니다.
- 재생 중에 이전·다음 버튼이나 스와이프로 곡을 넘기면, 이전 곡을 멈추고 도착한 곡을 이어서 재생합니다(단일 재생 유지).
- 30초 미리듣기가 끝나면 재생이 멈추고 진행 바는 처음으로 돌아갑니다.


#### 예외 및 연관 정책
- **예외 사항**: 유료 개발자 계정이나 스트리밍 유료 SDK가 필요한 인앱 풀곡 재생(MusicKit 등)은 1차 범위 밖으로 둔다([ADR-0015](../../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md)).
- **연관 정책 / 안건**:
  - [COM-009: 전역 음악 미리듣기](../COM/COM-009-global-audio-preview.md)
  - [SET-002: 곡을 열 음악 앱 선택](../SET/SET-002-music-app-selection.md)
  - [MAP-001: 2D 공간 타이포그래피 장르 맵](./MAP-001-2d-spatial-genre-map.md)
  - [ADR-0015: 곡·앨범 연결 아카이브 모델 및 0원 2단 재생](../../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md)

#### 옛 구현 근거 코드
- 백엔드: `Back/domain/.../curation/GetGenreCrateUseCase.kt`, `GenreCrate.kt`, `Back/api/.../genre/GenreCrateController.kt`, `Back/infrastructure/.../cache/RedisGenreCrateCache.kt` (#25)
- `Shared/Core/Domain/Crate/Sources/UseCases/FetchGenreCrateUseCaseImpl.swift`: 고른 음악 앱(`MusicAppPreference`, SET-002)으로 크레이트 조회 (#41)
- `Shared/Features/GenreCrate/Sources/GenreCrateInteractor.swift`: 곡 목록, 0건 안내 문구, "아카이브하기" 요청을 리스너로 전달 (#41). 받은 `RecordedTrack`(제목·아티스트)과 같은 곡을 빼고, 남은 곡이 0건이면 빈 크레이트 문구 (#45)
- `Shared/Features/GenreMap/Sources/GenreMapInteractor.swift` `recordedTracks(for:)`: 내 영역 시트의 More일 때만 아카이브의 곡 기록(앨범 기록 제외)을 크레이트에 넘긴다 (#45)
- `Shared/Core/Data/Crate/Sources/DTO/CrateBody.swift`: 응답의 `albums`는 읽지 않는다 (#45)
- iOS 크레이트 화면: `MusicSearch/Screens/Sources/GenreCrate/` — `GenreCrateScreenView`(장르 이름, 곡 줄과 ＋ 아카이브하기 버튼, 로딩·0건·실패와 다시 시도, 닫기), `GenreCrateDisplay`(부제 `아티스트 · 앨범`, 작은 썸네일 우선) (#45)
- `Shared/Features/ArchiveEditor/Sources/ArchiveItemDraft+Start.swift`: `ArchiveEditorStart.prefilled`로 세부장르와 작품 정보를 미리 채운 새 기록 (#41)
- `Shared/Features/GenreMap/Sources/GenreMapInteractor.swift`: 화면이 보일 때마다 다시 판정해 저장한 세부장르를 내 영역으로 바꾼다 (#41)
- `Shared/App/Sources/Root/RootInteractor.swift`·`ArchiveEditorPrefill+Crate.swift`: 크레이트의 곡을 `ArchiveEditorStart.prefilled`로 바꿔 기록 화면을 열고, `RootRouter.refreshAfterSave`가 저장 뒤 장르 맵을 다시 판정한다 (#41)
- (구현 예정) `Core/Audio`(30초 청음)

#### 옛 주요 값 및 원문 표현식
- `최대 20건, 아티스트당 2건, λ 0.35, 30초 1탭 청음, 0건 시 TRACKS_UNAVAILABLE`

#### 옛 검증 방법
- `Phase 1(크레이트 다양성·0건 실패 테스트) · Phase 3(청음 배타성 및 편입 후 맵 전환 테스트)`
- `Shared: FetchGenreCrateUseCaseTests(고른 앱 전달, 0건 오류), GenreCrateInteractorTests(목록, 0건 문구, 실패·다시 시도, 아카이브하기, 기록한 곡 제외·모두 제외 시 빈 문구), ArchiveEditorInteractorTests(크레이트에서 미리 채운 새 기록), GenreMapInteractorTests(저장 뒤 내 영역 시트 전환, 내 영역 More만 곡 기록을 넘김), RootRoutingTests(크레이트 곡 → 미리 채운 기록 화면, 새 기록 저장 → 장르 맵 내 영역 전환) · iOS: GenreCrateDisplayTests(부제, 썸네일, 로딩·안내·목록 내용)`

#### 옛 비고
- `WTR-010(식별자 정규화)·WTR-011(고른 앱 기준 링크/이미지 보강) 공통 규칙 계승`
- `Shared 해석: 기록 시트에 세부장르와 함께 고른 작품의 종류·제목·아티스트·앨범명·커버 URL도 미리 채운다. 정책 본문은 세부장르만 적고 있다`
- `0건(TRACKS_UNAVAILABLE)은 다시 시도 없이 안내만 한다. 그 밖의 실패 문구는 정책에 없어 '크레이트를 불러오지 못했습니다.' + 다시 시도로 두었다 (OQ-MAP-001)`
</details>
