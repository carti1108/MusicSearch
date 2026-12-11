# [MAP-001] 2D 공간 타이포그래피 장르 맵 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 취향 지도 화면 (`TasteMap`), 장르 맵 API (`GET /api/v1/genres/map`) | `Shared/Features/GenreMap`, `iOS/TasteMap`, `Back` | 2026-12-11 |

---

## 1. 정책 개요
백엔드 순수 장르 그래프([REC-001](../REC/REC-001-recommendation-engine.md))가 산출한 2D 공간 좌표 위에 세부장르를 타이포그래피로 배치하고, 사용자의 로컬 아카이브 데이터와 결합해 **내 영역과 미개척 인접 경계**를 시각화하는 규칙을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 및 기준 |
| :--- | :--- |
| **표현 방식** | EverySound 스타일의 **2D 공간 좌표 · 타이포그래피 평면 (Pan & Zoom)**. 우주·성좌·행성 같은 코스믹 비주얼 컨셉은 사용하지 않는다 |
| **3단계 위계 판정** | 1. **내 영역**: 사용자의 아카이브 항목이 **1건 이상** 속한 세부장르 (건수에 따라 강조)<br>2. **인접 미개척**: 아카이브 **0건**이면서, 내 영역 세부장르의 `neighborIds` 또는 `parentIds`에 직접 연결된 세부장르<br>3. **원거리**: 그 외 모든 세부장르 |
| **내 영역 글자 크기** | 기록 건수에 따라 **3단계**: 1건 / 2~4건 / 5건 이상. 단계별 실제 크기(pt)는 플랫폼 디자인이 정한다 |
| **강약** | 내 영역은 **진하고 굵게**, 미개척은 **흐리게** 그린다. 인접 미개척은 원거리보다 한 단계 진하게 둔다(두 단계 유지). 흐린 글자도 읽을 수는 있어야 한다 |
| **표시 좌표** | 서버 좌표([REC-001-B](../REC/REC-001-recommendation-engine.md))를 x·y 각각 **순위로 바꿔 지도 전체에 고르게** 편다. 좌우·위아래 순서는 지키지만 장르 사이 거리 비율은 그대로가 아니다 |
| **처음 위치** | 지도를 처음 열면 **기록이 가장 많은 내 영역 세부장르**를 화면 가운데에 둔다. 건수가 같으면 **가장 최근에 들은** 쪽. 내 영역이 없으면 지도 가운데 |
| **글자 겹침** | 세부장르 글자가 겹치면 서로 밀어내 **모두 보이게** 한다. 그래서 글자 자리는 실제 좌표와 조금 다를 수 있다 |
| **보기 범위** | 지도는 늘 **전체 맵**(모든 세부장르)을 보인다. `내 주변만` 전환은 화면에서 뺐다(2026-12-10): 처음 위치가 가장 많이 기록한 장르로 맞춰지고 글자 크기·색으로 내 영역과 인접 미개척이 구분되므로 따로 거를 필요가 적다. 도메인의 `MapScope`·`visibleGenres(in:)`는 남겨 둔다 |
| **오프라인 / 초기 캐시** | `GET /api/v1/genres/map` 응답은 클라이언트에 캐시하며, 서버 미연결 시에도 내장 정적 번들 또는 마지막 캐시로 지도를 렌더링할 수 있다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- **세부장르 탭**: **하단 시트**를 띄운다. 시트가 떠 있어도 지도는 계속 움직일 수 있다. 시트 위쪽에는 장르 이름과 위계(내 영역은 `기록 n곡`, 미개척은 `인접 미개척` / `원거리`)를 고정해 보이고, 그 아래 내용만 스크롤한다.
- **내 영역 세부장르**: 시트에 그 장르로 **저장한 기록 목록**(곡·앨범 모두, 최근에 들은 순, 전부)과 **More**(크레이트, [MAP-002](./MAP-002-subgenre-crate-listening-and-archiving.md)) 버튼. 기록 목록은 시트 안에서 스크롤되고, More 버튼은 목록 맨 아래에 있어 끝까지 올리면 보인다. 기록을 탭하면 그 기록의 수정 화면이 열린다.
- **인접 미개척 세부장르**: 시트에 **연결된 내 세부장르**(인접 근거)와 **들어보기**(크레이트) 버튼.
- **원거리 세부장르**: 시트에 **들어보기**(크레이트) 버튼만.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 아카이브가 0건인 초기 상태에서는 모든 세부장르가 미개척으로 표시되며, 상단에 "첫 곡·앨범을 아카이브해 내 취향 좌표를 찍어보세요" 안내를 노출합니다.
- **연관 정책 / 안건**:
  - [REC-001: 순수 장르 그래프·2D 좌표·크레이트 엔진](../REC/REC-001-recommendation-engine.md)
  - [MAP-002: 세부장르 크레이트 청음 및 편입](./MAP-002-subgenre-crate-listening-and-archiving.md)
  - [ARC-019: 앨범-트랙 연결 아카이빙](../ARC/ARC-019-album-track-archive-and-anchor.md)
  - [ADR-0014: 아카이브 중심·순수 장르 그래프 및 2D 공간 맵](../../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `Back`: `GET /api/v1/genres/map` (`api/.../genre/GenreMapController.kt`, 좌표·`neighborIds` 산출은 [REC-001-B](../REC/REC-001-recommendation-engine.md))
- `Shared/Core/Domain/GenreMap/Sources/UseCases/ClassifyGenreMapUseCaseImpl.swift`: 3단계 위계 판정(`ClassifyGenreMapUseCase.execute`). 판정 결과(`GenreMapTiers`)와 보기 범위(`MapScope`) 등 모델은 `Shared/Core/Domain/GenreMap/Sources/Entities/` (#39)
- `Shared/Core/Domain/GenreMap/Sources/UseCases/FetchGenreMapUseCaseImpl.swift`: 서버 → 마지막 캐시 → 내장 데이터 순 로딩. API 호출은 `Shared/Core/Data/GenreMap/Sources/GenreMapRepositoryImpl.swift`(DTO 변환)와 `Shared/Core/Infrastructure/GenreMap/Sources/GenreMapRemoteDataSourceImpl.swift`(요청) (#40)
- `Shared/Core/Domain/GenreMap/Sources/UseCases/FetchGenreMapSnapshotUseCaseImpl.swift`: 맵과 아카이브 항목을 불러와 판정(`GenreMapSnapshot`) (#41)
- 처음 위치(#44): `GenreMapSnapshot.focusGenreID`(Shared Domain)를 Interactor가 `GenreMapViewState.focusGenreID`로 넘긴다
- `Shared/Features/GenreMap/Sources/GenreMapInteractor.swift`: 보기 범위 전환, 0건 안내, 세부장르 탭 시 하단 시트, 화면이 보일 때마다 다시 판정. 시트 내용은 `GenreMapSheet+Snapshot.swift`, 들어보기·More(`crateTapped`, 모든 위계)는 `GenreMapRouter`가 크레이트를 `crate` 슬롯에 붙인다 (#41, #45)
- `Shared/App/Sources/Root/RootInteractor.swift`: 내 영역 시트에서 고른 기록(`didRequestEditArchiveItem`)은 `routeToEditor(.edit)`로 수정 화면을 연다 (#45)
- iOS 지도 화면(#44): `MusicSearch/Screens/Sources/GenreMap/` — `GenreMapScreenView`(0건 안내·실패 다시 시도·세부장르 시트), `GenreMapSheetView`(위계, 내 영역 More와 저장한 기록 목록, 인접 근거와 들어보기), `GenreMapCanvas`(`UIScrollView` 글자 평면, 밀기·확대 0.4~3배, 오므리기·두 번 탭·두 손가락 탭·＋/− 버튼, 처음 위치는 포커스 세부장르), `GenreLabelLayout`(겹친 글자 밀어내기), `GenreMapDisplay`(위계별 글자 단계와 강약: 내 영역 600·900 굵기 + `textPrimary`, 인접 `textSecondary`, 원거리 `textDisabled`, `GenreMapPlane.spreadPositions` 순위 펴기)
- iOS 마지막 캐시(#43): `MusicSearch/Platform/Sources/GenreMap/GenreMapCacheImpl.swift` (Caches 폴더 JSON, 없거나 깨졌으면 캐시 없음)
- iOS 내장 정적 번들(#44): `MusicSearch/Platform/Resources/genre-map.json`(`GET /api/v1/genres/map` 응답 저장본)을 `BundledGenreMap`이 읽어 `IOSAppEnvironment`가 넘긴다. 없거나 깨졌으면 빈 목록

### 주요 값 및 원문 표현식
- `3단계 위계(내 영역 >= 1건 / 인접 미개척 == 0건 & neighborIds|parentIds 연결 / 원거리), 보기 범위: 전체 맵만 (내 주변만은 화면에서 뺌)`

### 검증 방법
- `Phase 1(백엔드 2D 좌표 결정성 테스트) · Phase 2(Shared/Core/Domain/GenreMap/Tests ClassifyGenreMapUseCaseTests: 위계 경계값, 건수 집계, 0건, 필터) · Shared/Features/GenreMap/Tests GenreMapInteractorTests(범위 전환, 0건 안내, 내 영역 기록 목록(최근 순)·인접·원거리 시트, 기록 탭 → 리스너, 내 영역 More·미개척 들어보기 크레이트 진입, 저장 뒤 시트 전환, refresh 재판정, 로딩 실패·다시 시도) · Shared/App/Tests RootRoutingTests(시트 기록 탭 → 수정 화면 모달)`
- `MusicSearch/Platform/Tests/GenreMap/GenreMapCacheImplTests`: 저장 전 nil, 저장 후 재생성해도 같은 노드, 깨진 파일 nil
- `MusicSearch/Platform/Tests/GenreMap/BundledGenreMapTests`: 내장 파일에 노드가 있고 ID가 겹치지 않으며 좌표가 -1~1, 파일 없음·깨짐은 빈 목록
- `Shared/Core/Domain/GenreMap/Tests/GenreMapSnapshotTests`: 처음 위치는 기록이 가장 많은 장르, 같으면 최근에 들은 장르, 0건이면 없음. `GenreMapInteractorTests`가 화면 상태로 넘기는지 확인
- `MusicSearch/Screens/Tests/Screens/GenreMapDisplayTests`: 내영역 글자 단계 경계(1 / 2·4 / 5건)와 크기(17 / 24 / 42pt), 인접·원거리 단계, 위계별 굵기·색 강약, 순위 펴기(순서 유지·양끝까지·같은 값 같은 자리·하나면 가운데), 보기 범위 이름, 시트 설명 문구
- `MusicSearch/Screens/Tests/Screens/GenreLabelLayoutTests`: 겹친 글자를 떼어 놓고, 겹치지 않은 글자는 그대로, 한 자리에 모인 글자도 모두 풀림

### 비고
- `시각 스타일링 세부사항은 Phase 4에서 디자인 시스템 토큰에 맞춰 폴리싱`
- `인접 판정은 내 영역 세부장르의 neighborIds·parentIds에 든 장르만 본다(한 방향). neighborIds는 유사도 상위 목록이라 대칭이 아니다`
- `아카이브 0건이면 모든 세부장르를 인접 미개척(연결된 내 장르 없음)으로 판정하므로 '내 주변만'에서도 전부 보인다. 지도에 없는 장르 ID를 가진 항목은 판정에서 무시한다`
- `Shared 시트 해석: 내 영역 기록 목록은 GenreMapSnapshot.items(inGenre:)(청취일 최신 순), 연결된 내 세부장르는 판정의 connectedMineIDs. 원거리 장르도 같은 미개척 시트(인접 근거 없음)를 쓴다. 최근 메모·공유 계보·대표작은 2026-12-11에 시트에서 뺐다`
- `지도 로딩 실패 문구는 정책에 없어 '지도를 불러오지 못했습니다.' + 다시 시도로 두었다 (OQ-MAP-001)`
- `iOS 글자 크기: 내 영역 1건 17pt / 2~4건 24pt / 5건 이상 42pt, 인접 미개척 16pt, 원거리 14pt (GenreMapDisplay, #44)`

### 변경 이력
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
