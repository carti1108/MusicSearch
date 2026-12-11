# [MAP-002] 세부장르 크레이트(Crate) 청음 및 편입 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 장르 허브·크레이트 시트, 크레이트 API (`GET /api/v1/genres/{genreId}/crate`) | `Shared/Features/GenreCrate`, `Core/Audio`, `Back` | 2026-12-11 |

---

## 1. 정책 개요
2D 장르 맵([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 선택한 세부장르의 대표 곡을 **크레이트(Crate)** 형태로 청음하고, 마음에 든 곡만 사용자의 아카이브([ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md))에 직접 편입하는 규칙을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 및 기준 |
| :--- | :--- |
| **크레이트 구성** | `GET /api/v1/genres/{genreId}/crate?app={musicApp}`로 해당 세부장르의 대표 곡 최대 **20건**(아티스트당 최대 **2건**, 인기도 감쇄 $\lambda=0.35$)을 조회해 **곡만** 보인다 ([REC-001-D](../REC/REC-001-recommendation-engine.md)). 응답의 대표 앨범은 앱에서 쓰지 않는다 |
| **인앱 30초 청음** | `COM-009`(iTunes Search API 30초 m4a 미리듣기, 무비용·무인증)를 사용한다. 크레이트 화면에서는 기존 롱프레스(Peek & Play) 외에 **재생 버튼 1탭 재생/정지**를 함께 지원한다 |
| **풀곡 감상 (외부 앱)** | 전곡 감상은 `SET-002`(고른 음악 앱: Spotify / Apple Music) 딥링크로 연결한다. 미리듣기 미지원 곡은 외부 검색 링크(음악 앱 또는 YouTube 검색)로 폴백한다 |
| **아카이브 편입** | 크레이트 곡에서 "아카이브하기"를 선택하면 해당 세부장르가 미리 채워진 곡 기록 시트(앨범은 기록 시트에서 연결)([ARC-015](../ARC/ARC-015-predefined-genres-metadata-scope.md), [ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md))가 열린다. 저장 완료 즉시 2D 맵에서 해당 세부장르가 **내 영역**으로 전환된다 |
| **진입 경로** | 지도의 세부장르 하단 시트([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 연다. 미개척은 **들어보기**, 내 영역은 **More** |
| **내 영역 크레이트** | 이미 아카이브에 **곡으로 기록한 곡**은 **크레이트에서 뺀다**(같은 결의 새 작품을 찾는 용도). 제목·아티스트가 같으면 같은 곡으로 본다. 앨범으로만 기록한 경우 그 수록곡은 빼지 않는다. 빼고 남은 것이 0건이면 빈 크레이트 문구를 쓴다. |
| **빈 크레이트 / 실패** | 해당 세부장르의 카탈로그 곡이 0건이면 백엔드는 `TRACKS_UNAVAILABLE`(502)을 반환하며([COM-008](../COM/COM-008-bff-api-error-response.md)), 대체 자동 추천을 넣지 않고 `해당 장르의 청음 가능한 곡이 아직 없습니다.`를 안내한다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 단일 재생 배타성([COM-009-E](../COM/COM-009-global-audio-preview.md))을 유지해 다른 크레이트 항목을 탭하면 이전 재생이 즉시 정지됩니다.
- 시트를 닫거나 화면을 이탈하면 재생 중인 미리듣기가 자동으로 정지됩니다.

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
- `Shared/Features/GenreCrate/Sources/GenreCrateInteractor.swift`: 앨범·곡 목록, 0건 안내 문구, "아카이브하기" 요청을 리스너로 전달 (#41)
- `Shared/Features/ArchiveEditor/Sources/ArchiveItemDraft+Start.swift`: `ArchiveEditorStart.prefilled`로 세부장르와 작품 정보를 미리 채운 새 기록 (#41)
- `Shared/Features/GenreMap/Sources/GenreMapInteractor.swift`: 화면이 보일 때마다 다시 판정해 저장한 세부장르를 내 영역으로 바꾼다 (#41)
- `Shared/App/Sources/Root/RootInteractor.swift`·`ArchiveEditorPrefill+Crate.swift`: 크레이트의 곡·앨범을 `ArchiveEditorStart.prefilled`로 바꿔 기록 화면을 열고, `RootRouter.refreshAfterSave`가 저장 뒤 장르 맵을 다시 판정한다 (#41)
- (구현 예정) `Core/Audio`(30초 청음)

### 주요 값 및 원문 표현식
- `최대 20건, 아티스트당 2건, λ 0.35, 30초 1탭/롱프레스 청음, 0건 시 TRACKS_UNAVAILABLE`

### 검증 방법
- `Phase 1(크레이트 다양성·0건 실패 테스트) · Phase 3(청음 배타성 및 편입 후 맵 전환 테스트)`
- `Shared: FetchGenreCrateUseCaseTests(고른 앱 전달, 0건 오류), GenreCrateInteractorTests(목록, 0건 문구, 실패·다시 시도, 아카이브하기), ArchiveEditorInteractorTests(크레이트에서 미리 채운 새 기록), GenreMapInteractorTests(저장 뒤 내 영역 시트 전환), RootRoutingTests(크레이트 곡·앨범 → 미리 채운 기록 화면, 새 기록 저장 → 장르 맵 내 영역 전환)`

### 비고
- `WTR-010(식별자 정규화)·WTR-011(고른 앱 기준 링크/이미지 보강) 공통 규칙 계승`
- `Shared 해석: 기록 시트에 세부장르와 함께 고른 작품의 종류·제목·아티스트·앨범명·커버 URL도 미리 채운다. 정책 본문은 세부장르만 적고 있다`
- `0건(TRACKS_UNAVAILABLE)은 다시 시도 없이 안내만 한다. 그 밖의 실패 문구는 정책에 없어 '크레이트를 불러오지 못했습니다.' + 다시 시도로 두었다 (OQ-MAP-001)`

### 변경 이력
- `2026-12-11 진입 경로를 하단 시트로 되돌리고, 기록 목록과 인접 근거는 크레이트 위쪽이 아니라 지도 시트에서 보임 (MAP-001, #45)`
- `2026-12-11 크레이트를 곡만 보이게 변경(앨범 표시·편입 제외, 응답의 대표 앨범은 쓰지 않음), 내 영역 크레이트는 곡으로 기록한 곡만 뺌 (#45)`
- `2026-12-10 지도 말풍선 진입 경로 추가, 내 영역 크레이트(기록한 작품 제외, 기록 건수·대표작 표시)와 미개척 크레이트 위쪽 연결 근거 추가 (#45)`
- `2026-12-06 Shared Root 조립 근거 코드·검증 방법 추가 (규칙 변경 없음, #41)`
- `2026-12-06 Shared 크레이트 화면·조회 유스케이스·기록 시트 미리 채우기 구현 근거 코드와 검증 방법 추가, 대상 모듈 경로를 Features/GenreCrate로 정정 (규칙 변경 없음, #41)`
- `2026-12-03 신설: 세부장르 크레이트 청음(30초 + 외부 앱) 및 아카이브 편입 규칙 수립 (ADR-0014, ADR-0015)`
</details>
