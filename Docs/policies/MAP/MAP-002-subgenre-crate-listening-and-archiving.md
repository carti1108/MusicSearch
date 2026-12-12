# [MAP-002] 세부장르 크레이트(Crate) 청음 및 편입 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 장르 허브·크레이트 시트, 크레이트 API (`GET /api/v1/genres/{genreId}/crate`) | `Shared/Features/GenreCrate`, `Core/Audio`, `Back` | 2026-12-12 |

---

## 1. 정책 개요
> **폐기 (2026-12-12)**: 지도는 곡을 추천하지 않는다. 맞닿은 세부장르는 [MAP-001](./MAP-001-2d-spatial-genre-map.md) 지도에 이름만 보이고, 찾아 듣는 것은 사용자에게 맡긴다. 아래 내용은 기록으로 남긴다.

2D 장르 맵([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 선택한 세부장르의 대표 곡을 **크레이트(Crate)** 형태로 청음하고, 마음에 든 곡만 사용자의 아카이브([ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md))에 직접 편입하는 규칙을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 및 기준 |
| :--- | :--- |
| **크레이트 구성** | `GET /api/v1/genres/{genreId}/crate?app={musicApp}`로 해당 세부장르의 대표 곡 최대 **20건**(아티스트당 최대 **2건**, 인기도 감쇄 $\lambda=0.35$)을 조회해 **곡만** 보인다 ([REC-001-D](../REC/REC-001-recommendation-engine.md)). 응답의 대표 앨범은 앱에서 쓰지 않는다 |
| **인앱 30초 청음** | `COM-009`(iTunes Search API 30초 m4a 미리듣기, 무비용·무인증)를 사용한다. 크레이트 화면 아래 컨트롤 바의 **재생 버튼 1탭으로 재생/정지**한다. 롱프레스 재생은 없다(COM-009-A 폐기). 크레이트를 닫으면 정지하고, 앱을 벗어나면 계속 재생한다(COM-009-J) |
| **풀곡 감상 (외부 앱)** | 전곡 감상은 `SET-002`(고른 음악 앱: Spotify / Apple Music) 딥링크로 연결한다. 미리듣기 미지원 곡은 외부 검색 링크(음악 앱 또는 YouTube 검색)로 폴백한다 |
| **아카이브 편입** | 크레이트 화면의 **하트를 누르면 기록 시트 없이 곡 기록으로 바로 저장**한다. 제목·아티스트·앨범명은 크레이트 곡 그대로, 장르는 해당 세부장르([ARC-015](../ARC/ARC-015-predefined-genres-metadata-scope.md), [ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md)), 그 밖의 값은 [ARC-002](../ARC/ARC-002-default-metadata-values.md) 기본값(평점 3.0, 청취일 현재 등)이다. 같은 크레이트 화면에서 **하트를 다시 누르면 방금 저장한 기록을 지운다**. 이미 아카이브에 같은 기록([ARC-003-A](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md))이 있는 곡은 **처음부터 채운 하트**로 보이고, 누르면 지우지 않고 **그 기록의 편집 화면**을 연다([ARC-003-D](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md)). 저장한 곡은 화면을 닫을 때까지 크레이트에 남고, 다음에 열 때 "내 영역 크레이트" 규칙으로 빠진다. 저장 즉시 2D 맵에서 해당 세부장르가 **내 영역**으로 전환된다. 평점·메모는 아카이브에서 그 기록을 열어 고친다 |
| **진입 경로** | 지도의 세부장르 하단 시트([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 연다. 미개척은 **들어보기**, 내 영역은 **More** |
| **내 영역 크레이트** | 이미 아카이브에 **곡으로 기록한 곡**은 **크레이트에서 뺀다**(같은 결의 새 작품을 찾는 용도). 제목·아티스트가 같으면 같은 곡으로 본다. 앨범으로만 기록한 경우 그 수록곡은 빼지 않는다. 빼고 남은 것이 0건이면 빈 크레이트 문구를 쓴다. |
| **빈 크레이트 / 실패** | 해당 세부장르의 카탈로그 곡이 0건이면 백엔드는 `TRACKS_UNAVAILABLE`(502)을 반환하며([COM-008](../COM/COM-008-bff-api-error-response.md)), 대체 자동 추천을 넣지 않고 `해당 장르의 청음 가능한 곡이 아직 없습니다.`를 안내한다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 단일 재생 배타성([COM-009-E](../COM/COM-009-global-audio-preview.md))을 유지해 다른 크레이트 항목을 탭하면 이전 재생이 즉시 정지됩니다.
- 시트를 닫거나 화면을 이탈하면 재생 중인 미리듣기가 자동으로 정지됩니다.
- 재생 중에 이전·다음 버튼이나 스와이프로 곡을 넘기면, 이전 곡을 멈추고 도착한 곡을 이어서 재생합니다(단일 재생 유지).
- 30초 미리듣기가 끝나면 재생이 멈추고 진행 바는 처음으로 돌아갑니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 유료 개발자 계정이나 스트리밍 유료 SDK가 필요한 인앱 풀곡 재생(MusicKit 등)은 1차 범위 밖으로 둔다([ADR-0015](../../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md)).
- **연관 정책 / 안건**:
  - [COM-009: 전역 음악 미리듣기](../COM/COM-009-global-audio-preview.md)
  - [SET-002: 곡을 열 음악 앱 선택](../SET/SET-002-music-app-selection.md)
  - [MAP-001: 2D 공간 타이포그래피 장르 맵](./MAP-001-2d-spatial-genre-map.md)
  - [ADR-0015: 곡·앨범 연결 아카이브 모델 및 0원 2단 재생](../../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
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

### 주요 값 및 원문 표현식
- `최대 20건, 아티스트당 2건, λ 0.35, 30초 1탭 청음, 0건 시 TRACKS_UNAVAILABLE`

### 검증 방법
- `Phase 1(크레이트 다양성·0건 실패 테스트) · Phase 3(청음 배타성 및 편입 후 맵 전환 테스트)`
- `Shared: FetchGenreCrateUseCaseTests(고른 앱 전달, 0건 오류), GenreCrateInteractorTests(목록, 0건 문구, 실패·다시 시도, 아카이브하기, 기록한 곡 제외·모두 제외 시 빈 문구), ArchiveEditorInteractorTests(크레이트에서 미리 채운 새 기록), GenreMapInteractorTests(저장 뒤 내 영역 시트 전환, 내 영역 More만 곡 기록을 넘김), RootRoutingTests(크레이트 곡 → 미리 채운 기록 화면, 새 기록 저장 → 장르 맵 내 영역 전환) · iOS: GenreCrateDisplayTests(부제, 썸네일, 로딩·안내·목록 내용)`

### 비고
- `WTR-010(식별자 정규화)·WTR-011(고른 앱 기준 링크/이미지 보강) 공통 규칙 계승`
- `Shared 해석: 기록 시트에 세부장르와 함께 고른 작품의 종류·제목·아티스트·앨범명·커버 URL도 미리 채운다. 정책 본문은 세부장르만 적고 있다`
- `0건(TRACKS_UNAVAILABLE)은 다시 시도 없이 안내만 한다. 그 밖의 실패 문구는 정책에 없어 '크레이트를 불러오지 못했습니다.' + 다시 시도로 두었다 (OQ-MAP-001)`

### 변경 이력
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
