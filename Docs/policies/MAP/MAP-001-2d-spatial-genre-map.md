# [MAP-001] 2D 공간 타이포그래피 장르 맵 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 취향 지도 화면 (`TasteMap`), 장르 맵 API (`GET /api/v1/genres/map`) | `Shared/Features/GenreMap`, `iOS/TasteMap`, `Back` | 2026-12-25 |

---

## 1. 정책 개요
백엔드 순수 장르 그래프([REC-001](../REC/REC-001-recommendation-engine.md))가 산출한 2D 공간 좌표 위에 세부장르를 타이포그래피로 배치하고, 사용자의 로컬 아카이브 데이터와 결합해 **모든 세부장르를 내 영역, 인접 미개척, 원거리 순으로 진하게** 그리는 규칙을 정의합니다. 지도는 곡을 추천하지 않는다. 고른 세부장르에서 디깅을 시작할 수는 있고([MAP-002](./MAP-002-subgenre-crate-listening-and-archiving.md)), 듣고 고르는 일은 사용자가 한다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 및 기준 |
| :--- | :--- |
| **표현 방식** | EverySound 스타일의 **2D 공간 좌표 · 타이포그래피 평면 (Pan & Zoom)**. 우주·성좌·행성 같은 코스믹 비주얼 컨셉은 사용하지 않는다 |
| **표시 대상** | 지도는 **장르 사전의 모든 세부장르를 점으로** 그린다. 아카이브가 0건이어도 점과 대분류 이름은 그리고 그 위에 안내를 띄운다 ([ADR-0024](../../adr/ADR-0024-genre-map-full-dot-graph.md)) |
| **3단계 위계 판정** | 1. **내 영역**: 사용자의 아카이브 항목이 **1건 이상** 속한 세부장르 (건수에 따라 강조)<br>2. **인접 미개척**: 아카이브 **0건**이면서, 내 영역 세부장르의 `neighborIds` 또는 `parentIds`에 직접 연결된 세부장르<br>3. **원거리**: 그 외 모든 세부장르 |
| **내 영역 글자 크기** | 기록 건수에 따라 **3단계**: 1건 / 2~4건 / 5건 이상. 단계별 실제 크기(pt)는 플랫폼 디자인이 정한다 |
| **강약** | 점과 글자 모두 **내 영역 > 인접 미개척 > 원거리** 순으로 진하게 그린다. 내 영역 점은 기록 건수 3단계에 맞춰 커지고, 원거리 점은 가장 작고 연하다. 라이트·다크 모두 디자인 토큰 글자 단계(`textPrimary` > `textSecondary` > `textDisabled`)로 그리고, **탭한 장르의 연결선·고른 장르 테두리·점 번짐만 포인트 색(`accentTint`, Visor Bronze)**으로 그린다. 2배 미만 점 둘레에 **아주 약한 포인트 색 번짐**을 준다(내 영역 점 반지름 2.5배까지 20%, 인접 미개척 2배까지 10%, 원거리는 번짐 없음, 최대 20%). 이름 글자에는 번짐을 주지 않는다. 연한 글자도 읽을 수는 있어야 한다 |
| **점과 이름** | **2배 미만** 확대에서는 점만 그리고 세부장르 이름은 그리지 않는다. **2배 이상**에서는 점 없이 이름만 그 장르 자리에 그린다. 이름이 겹치면 **내 영역(기록 많은 순) > 인접 미개척 > 원거리** 순으로 남기고 나머지는 숨긴다(같으면 지도 순서). 숨긴 이름은 더 확대해 겹치지 않으면 나타난다 |
| **대분류 이름** | 대분류마다 속한 세부장르 좌표의 x·y **중앙값** 위치에 크고 연한 대분류 이름을 둔다. **1.5배 미만** 확대에서만 보인다. 대분류별 색은 쓰지 않는다 |
| **연결선** | 내 영역끼리, 내 영역과 인접 미개척 사이의 `neighborIds`·`parentIds` 연결만 연한 선으로 그린다. 세부장르를 탭하면 그 장르의 연결선만 진하게 한다. 원거리 장르끼리의 선은 그리지 않는다 |
| **표시 좌표** | 서버 좌표([REC-001-B](../REC/REC-001-recommendation-engine.md), t-SNE)를 **비율 그대로** 지도에 놓는다 |
| **처음 위치** | 지도를 처음 열면 **기록이 가장 많은 내 영역 세부장르**를 화면 가운데에 둔다. 건수가 같으면 **가장 최근에 들은** 쪽. 내 영역이 없으면 지도 가운데 |
| **글자 겹침** | 글자는 밀어내지 않고 늘 제자리에 둔다. 겹친 이름은 위 순서로 숨긴다 |
| **보기 범위** | 보기 범위 전환은 없다. 늘 전체 지도를 그린다(2026-12-14) |
| **오프라인 / 초기 캐시** | `GET /api/v1/genres/map` 응답은 클라이언트에 캐시하며, 서버 미연결 시에도 내장 정적 번들 또는 마지막 캐시로 지도를 렌더링할 수 있다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- **세부장르 탭**: **하단 시트**를 띄운다. 시트가 떠 있어도 지도는 계속 움직일 수 있다. 시트 위쪽에는 장르 이름과 위계(내 영역은 `기록 n곡`, 인접은 `인접 미개척`), **`여기서 디깅`** 버튼([MAP-002-A](./MAP-002-subgenre-crate-listening-and-archiving.md))을 고정해 보이고, 그 아래 내용만 스크롤한다. 버튼은 세 위계 모두에 있다.
- **내 영역 세부장르**: 시트에 그 장르로 **저장한 기록 목록**(곡·앨범 모두, 최근에 들은 순, 전부). 기록 목록은 시트 안에서 스크롤되고, 기록을 탭하면 그 기록의 수정 화면이 열린다.
- **인접 미개척 세부장르**: 시트에 **연결된 내 세부장르**(인접 근거)만. 외부 검색 링크는 두지 않는다(장르 이름 검색은 결과가 고르지 않다).
- **원거리 세부장르**: 시트 위쪽에 장르 이름과 `미개척`, 그 아래 **가까운 장르**(`neighborIds` 이름)를 보인다.
- **탭 대상**: 2배 이상에서는 보이는 이름을 탭해 고른다. 2배 미만에서는 점이 작으므로 탭한 곳에서 가장 가까운 세부장르가 **22pt** 안에 있으면 그 장르를 고른다. 고를 장르가 없는 빈 곳을 탭하면 열린 시트를 닫는다.
- **고른 장르 표시**: 탭해 시트가 열린 세부장르는 이름(2배 미만은 점)을 테두리로 감싼다.
- 지도와 시트에서 곡을 추천하거나 들려주지 않는다. 듣기는 `여기서 디깅`으로 연 화면에서 한다([MAP-002](./MAP-002-subgenre-crate-listening-and-archiving.md)).

---

## 4. 예외 및 연관 정책
- **예외 사항**: 아카이브가 0건인 초기 상태에서는 모든 세부장르를 원거리처럼 연하게 그리고, 그 위에 "첫 곡·앨범을 아카이브해 내 취향 좌표를 찍어보세요" 안내를 노출합니다.
- **연관 정책 / 안건**:
  - [REC-001: 순수 장르 그래프·2D 좌표 엔진](../REC/REC-001-recommendation-engine.md)
  - [MAP-002: 장르 지도에서 세부장르 디깅](./MAP-002-subgenre-crate-listening-and-archiving.md)
  - [ARC-019: 앨범-트랙 연결 아카이빙](../ARC/ARC-019-album-track-archive-and-anchor.md)
  - [ADR-0014: 아카이브 중심·순수 장르 그래프 및 2D 공간 맵](../../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md)
  - [ADR-0024: 장르 지도를 전체 점 그래프로](../../adr/ADR-0024-genre-map-full-dot-graph.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `Back`: `GET /api/v1/genres/map` (`api/.../genre/GenreMapController.kt`, 좌표·`neighborIds` 산출은 [REC-001-B](../REC/REC-001-recommendation-engine.md))
- `Shared/Core/Domain/GenreMap/Sources/UseCases/ClassifyGenreMapUseCaseImpl.swift`: 3단계 위계 판정(`ClassifyGenreMapUseCase.execute`). 판정 결과(`GenreMapTiers`)와 보기 범위(`MapScope`) 등 모델은 `Shared/Core/Domain/GenreMap/Sources/Entities/` (#39)
- `Shared/Core/Domain/GenreMap/Sources/UseCases/FetchGenreMapUseCaseImpl.swift`: 서버 → 마지막 캐시 → 내장 데이터 순 로딩. API 호출은 `Shared/Core/Data/GenreMap/Sources/GenreMapRepositoryImpl.swift`(DTO 변환)와 `Shared/Core/Infrastructure/GenreMap/Sources/GenreMapRemoteDataSourceImpl.swift`(요청) (#40)
- `Shared/Core/Domain/GenreMap/Sources/UseCases/FetchGenreMapSnapshotUseCaseImpl.swift`: 맵과 아카이브 항목을 불러와 판정(`GenreMapSnapshot`) (#41)
- 처음 위치(#44): `GenreMapSnapshot.focusGenreID`(Shared Domain)를 Interactor가 `GenreMapViewState.focusGenreID`로 넘긴다
- `Shared/Features/GenreMap/Sources/GenreMapInteractor.swift`: 보기 범위 전환, 0건 안내, 세부장르 탭 시 하단 시트, 화면이 보일 때마다 다시 판정. 시트 내용은 `GenreMapSheet+Snapshot.swift`, `여기서 디깅`은 `digTapped`로 받아 장르 이름을 리스너에 넘긴다 (#41, #45, #110)
- `Shared/App/Sources/Root/RootInteractor.swift`: 내 영역 시트에서 고른 기록(`didRequestEditArchiveItem`)은 `routeToEditor(.edit)`로 수정 화면을 연다 (#45)
- 대분류 이름 자리·연결선(#81): `Shared/Core/Domain/GenreMap/Sources/Entities/GenreMapTiers+Overlay.swift`(`categoryCenters` 중앙값, `connections`), 대분류 이름 표 `GenreCategoryName.swift`. 원거리 시트는 `GenreMapSheet.distant`
- iOS 지도 화면(#44, #81): `MusicSearch/Screens/Sources/GenreMap/` — `GenreMapScreenView`(0건 안내·실패 다시 시도·세부장르 시트), `GenreMapSheetView`(위계, 저장한 기록 목록, 인접 근거, 원거리 가까운 장르), `GenreMapCanvas`(`UIScrollView` 빈 평면으로 평면 2600pt(장르 바깥 여백 580pt)에서 밀기·확대 0.2~8배, 오므리기·두 번 탭·두 손가락 탭·＋/− 버튼, 처음 위치는 포커스 세부장르), `GenreMapDrawing`(보이는 부분의 점·연결선·글자를 한 번에 그림, 탭은 글자 또는 22pt 안 가장 가까운 점, 내 영역·인접 접근성 요소), `GenreMapPalette`(두 모드 공통 토큰 위계 색, 포인트 색 강조·점 번짐 세기 `halo`), `GenreMapDisplay`(위계별 글자 단계·점 크기·강약, `GenreMapPlane.position` 비율 그대로 자리, 원거리 이름 2배·대분류 이름 1.5배 경계, `GenreLabelCulling` 원거리 이름 겹침 숨기기)
- iOS 마지막 캐시(#43): `MusicSearch/Platform/Sources/GenreMap/GenreMapCacheImpl.swift` (Caches 폴더 JSON, 없거나 깨졌으면 캐시 없음)
- iOS 내장 정적 번들(#44): `MusicSearch/Platform/Resources/genre-map.json`(`GET /api/v1/genres/map` 응답 저장본)을 `BundledGenreMap`이 읽어 `IOSAppEnvironment`가 넘긴다. 없거나 깨졌으면 빈 목록

### 주요 값 및 원문 표현식
- `3단계 위계(내 영역 >= 1건 / 인접 미개척 == 0건 & neighborIds|parentIds 연결 / 원거리), 그리는 장르: 전체, 원거리 이름은 확대 >= 2, 대분류 이름은 확대 < 1.5, 탭 반경 22pt`

### 검증 방법
- `Phase 1(백엔드 2D 좌표 결정성 테스트) · Phase 2(Shared/Core/Domain/GenreMap/Tests ClassifyGenreMapUseCaseTests: 위계 경계값, 건수 집계, 0건, 필터) · Shared/Features/GenreMap/Tests GenreMapInteractorTests(범위 전환, 0건 안내, 내 영역 기록 목록(최근 순)·인접·원거리 시트, 기록 탭 → 리스너, 세 위계의 여기서 디깅, 저장 뒤 시트 전환, refresh 재판정, 로딩 실패·다시 시도) · Shared/App/Tests RootRoutingTests(시트 기록 탭 → 수정 화면 모달)`
- `MusicSearch/Platform/Tests/GenreMap/GenreMapCacheImplTests`: 저장 전 nil, 저장 후 재생성해도 같은 노드, 깨진 파일 nil
- `MusicSearch/Platform/Tests/GenreMap/BundledGenreMapTests`: 내장 파일에 노드가 있고 ID가 겹치지 않으며 좌표가 -1~1, 파일 없음·깨짐은 빈 목록
- `Shared/Core/Domain/GenreMap/Tests/GenreMapSnapshotTests`: 처음 위치는 기록이 가장 많은 장르, 같으면 최근에 들은 장르, 0건이면 없음. `GenreMapInteractorTests`가 화면 상태로 넘기는지 확인
- `MusicSearch/Screens/Tests/Screens/GenreMapDisplayTests`: 내영역 글자 단계 경계(1 / 2·4 / 5건)와 크기(17 / 24 / 42pt), 인접·원거리 단계, 위계별 굵기·색 강약, 비율 그대로 자리, 원거리·대분류 이름 배율 경계, 점 크기 순서, 탭 반경 안 가장 가까운 장르, 원거리 이름 겹침 숨기기, 시트 설명 문구
- `Shared/Core/Domain/GenreMap/Tests/GenreMapTiersTests`: 대분류 이름 자리 중앙값, 내 영역에서 내 영역·인접으로만 한 번씩 잇는 연결선, 대분류 이름 표

### 비고
- `시각 스타일링 세부사항은 Phase 4에서 디자인 시스템 토큰에 맞춰 폴리싱`
- `대분류 이름은 하위 장르가 많은 대분류부터 자리를 잡고, 앞서 자리 잡은 대분류 이름과 겹치면 숨긴다. 장르 글자 아래에 깔린다 (#81)`
- `인접 판정은 내 영역 세부장르의 neighborIds·parentIds에 든 장르만 본다(한 방향). neighborIds는 유사도 상위 목록이라 대칭이 아니다`
- `아카이브 0건이면 판정은 모든 세부장르를 원거리로 둔다. 지도에 없는 장르 ID를 가진 항목은 판정에서 무시한다`
- `Shared 시트 해석: 내 영역 기록 목록은 GenreMapSnapshot.items(inGenre:)(청취일 최신 순), 연결된 내 세부장르는 판정의 connectedMineIDs. 원거리 장르는 가까운 장르(neighborIds 이름) 시트를 쓴다. 최근 메모·공유 계보·대표작은 2026-12-11에 시트에서 뺐다`
- `지도 로딩 실패 문구는 정책에 없어 '지도를 불러오지 못했습니다.' + 다시 시도로 두었다 (OQ-MAP-001)`
- `iOS 글자 크기: 내 영역 1건 17pt / 2~4건 24pt / 5건 이상 42pt, 인접 미개척 16pt, 원거리 14pt (GenreMapDisplay, #44). 점 반지름: 내 영역 4.5 / 6 / 8pt, 인접 3pt, 원거리 1.5pt. 점과 이름은 확대해도 화면에서 같은 크기 (#81)`

### 변경 이력
- `2026-12-25 정책 개요의 "맞닿은 세부장르만 그린다"를 2절 표시 대상(전체 세부장르, 2026-12-14)에 맞춤. 규칙은 그대로 (#110)`
- `2026-12-25 세 위계 시트에 여기서 디깅 버튼 추가, "청음시키지 않는다"를 지도와 시트로 한정 (MAP-002 개정, #110)`
- `2026-12-15 다크 모드 연보라 톤을 없애고 두 모드 모두 토큰 글자 단계로 그림. 탭한 연결선·고른 장르 테두리·점 번짐은 포인트 색(Visor Bronze), 번짐은 두 모드 모두 줌 (ADR-0024 6항 변경)`
- `2026-12-14 전체 세부장르를 점으로 그리고(원거리 숨김 결정 되돌림), 대분류 이름·내 영역 연결선 추가, 좌표는 순위 펴기 대신 서버 좌표 비율 그대로, 원거리 탭 시트, 빈 곳 탭은 시트 닫기, 2배 미만은 점만·2배 이상은 이름만 제자리에(겹치면 위계 순으로 숨김), 고른 장르 테두리, 지도 바깥 여백을 넓히고 0.2배까지 축소, 다크 모드는 연보라 톤에 아주 약한 점 번짐 (ADR-0024, #81)`
- `2026-12-12 지도는 내 영역과 인접 미개척만 그림(원거리·전체 맵 삭제, 0건이면 안내만), 좌표는 그리는 장르끼리 순위 펴기. 시트의 More·들어보기(크레이트)를 빼고 인접 시트는 연결된 내 장르만 보임. MAP-002 폐기 (#78)`
- `2026-12-11 시트 헤더(장르 이름·위계) 고정, 내 영역 위계 문구에서 '내 영역' 삭제(`기록 n곡`) (#45)`
- `2026-12-11 내 영역 버튼 이름을 더 들어보기에서 More로 바꾸고, 목록 맨 아래에 둠(시트 안 스크롤) (#45)`
- `2026-12-11 내 영역 시트를 대표작 한 줄 대신 저장한 기록 목록(최근 순, 탭하면 수정 화면)으로 바꾸고, 내 기록 보기(아카이브 필터 이동) 버튼을 뺌 (#45)`
- `2026-12-11 세부장르 탭을 말풍선에서 하단 시트로 되돌림(말풍선은 장르 맥락이 없고 이웃 글자를 가림). 시트에 위계, 내 영역 대표작, 인접 근거를 보이고 버튼은 위계별로 유지. 대표작·인접 근거를 크레이트 위쪽에서 시트로 옮김 (#45)`
- `2026-12-10 세부장르 탭을 하단 시트에서 글자 옆 말풍선 버튼으로 바꿈: 내 영역은 내 기록 보기·더 들어보기, 미개척은 들어보기. 내 영역 굵게·미개척 흐리게 강약 규칙 추가. 대표작은 크레이트 위쪽으로 옮김 (#45)`
- `2026-12-10 보기 범위 전환(전체 맵 / 내 주변만)을 화면에서 뺌: 늘 전체 맵. 도메인 MapScope는 유지 (#44)`
- `2026-12-08 표시 좌표를 x·y 순위로 펴서 지도 전체에 고르게 그리는 규칙 추가. 장르 덩어리 사이 빈 공간을 줄이려는 것 (#44)`
- `2026-12-08 처음 위치(기록이 가장 많은 내 영역 세부장르, 같으면 최근 청취)와 글자 겹침 밀어내기 규칙 추가, iOS 내 영역 큰 단계 글자를 36 → 42pt로 (#44)`
- `2026-12-08 iOS 지도 화면·내장 정적 번들 근거 코드와 검증 방법 추가, 내 영역 글자 크기 17 / 24 / 36pt(인접 16pt, 원거리 14pt)를 비고에 기록 (규칙 변경 없음, #44)`
- `2026-12-08 기준점 굵게 규칙 삭제, 시트 대표작을 평점 최고(같으면 최근 청취)로 자동 선정 (ARC-019 기준점 폐지)`
- `2026-12-07 iOS 장르 맵 파일 캐시 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-12-07 내 영역 글자 크기 3단계(1 / 2~4 / 5건 이상)와 기준점 굵게 규칙 추가 (#42)`
- `2026-12-06 Shared Root 조립 근거 코드·검증 방법 추가 (규칙 변경 없음, #41)`
- `2026-12-06 Shared 장르 맵 화면 Interactor 구현 근거 코드·검증 방법 추가, 시트 해석과 로딩 실패 문구를 비고에 기록 (규칙 변경 없음, #41)`
- `2026-12-04 Shared 맵 로딩·폴백 구현 근거 코드 추가. 폴백은 연결 실패·5xx에서만 하고 4xx·취소·깨진 응답은 그대로 오류 (#40)`
- `2026-12-04 Shared 위계 판정 구현, 인접 판정 방향·0건 처리 해석을 비고에 명시 (#39)`
- `2026-12-04 Back GET /api/v1/genres/map 구현 (#22)`
- `2026-12-03 신설: EverySound식 2D 공간 타이포그래피 장르 맵 및 3단계 위계 규칙 수립 (ADR-0014)`
</details>
