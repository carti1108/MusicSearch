# [MAP-001] 2D 공간 타이포그래피 장르 맵 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 취향 지도 화면 (`TasteMap`), 장르 맵 API (`GET /api/v1/genres/map`) | `Shared/Features/GenreMap`, `iOS/TasteMap`, `Back` | 2026-12-08 |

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
| **보기 범위 필터** | `전체 맵` (모든 세부장르 노출) / `내 주변만` (내 영역 + 인접 미개척만 노출) 전환 지원 |
| **오프라인 / 초기 캐시** | `GET /api/v1/genres/map` 응답은 클라이언트에 캐시하며, 서버 미연결 시에도 내장 정적 번들 또는 마지막 캐시로 지도를 렌더링할 수 있다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- **내 영역 세부장르 탭**: 하단 시트에 해당 세부장르의 대표작(그 장르에서 평점이 가장 높은 기록 하나, 같으면 최근에 들은 것), 최근 메모, 기록 건수가 표시되며 아카이브 필터 화면으로 바로 이동할 수 있습니다.
- **인접 미개척 / 원거리 세부장르 탭**: 하단 시트에 인접 근거(공유 계보·연결된 내 세부장르)와 크레이트 청음([MAP-002](./MAP-002-subgenre-crate-listening-and-archiving.md)) 진입이 열립니다.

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
- `Shared/Features/GenreMap/Sources/GenreMapInteractor.swift`: 보기 범위 전환, 0건 안내, 세부장르 탭 시 하단 시트, 화면이 보일 때마다 다시 판정. 시트 내용은 `GenreMapSheet+Snapshot.swift`, 크레이트는 `GenreMapRouter`가 `crate` 슬롯에 붙인다 (#41)
- `Shared/App/Sources/Root/RootRouter.swift`: "아카이브에서 보기"는 아카이브 탭으로 바꾸고 쌓인 화면을 내린 뒤 그 세부장르로 거른다(`ArchiveRouting.applyGenreFilter`) (#41)
- (구현 예정) `iOS` (`RIBsUIKit` 기반 Pan/Zoom 평면, #44)
- iOS 마지막 캐시(#43): `MusicSearch/Platform/Sources/GenreMap/GenreMapCacheImpl.swift` (Caches 폴더 JSON, 없거나 깨졌으면 캐시 없음). 내장 정적 번들은 #44에서 붙인다

### 주요 값 및 원문 표현식
- `3단계 위계(내 영역 >= 1건 / 인접 미개척 == 0건 & neighborIds|parentIds 연결 / 원거리), 필터: 전체 맵 | 내 주변만`

### 검증 방법
- `Phase 1(백엔드 2D 좌표 결정성 테스트) · Phase 2(Shared/Core/Domain/GenreMap/Tests ClassifyGenreMapUseCaseTests: 위계 경계값, 건수 집계, 0건, 필터) · Shared/Features/GenreMap/Tests GenreMapInteractorTests(범위 전환, 0건 안내, 내 영역·인접·원거리 시트, 아카이브 필터·크레이트 진입, 저장 뒤 시트 전환, refresh 재판정, 로딩 실패·다시 시도) · Shared/App/Tests RootRoutingTests(아카이브에서 보기 → 탭 전환과 필터)`
- `MusicSearch/Platform/Tests/GenreMap/GenreMapCacheImplTests`: 저장 전 nil, 저장 후 재생성해도 같은 노드, 깨진 파일 nil

### 비고
- `시각 스타일링 세부사항은 Phase 4에서 디자인 시스템 토큰에 맞춰 폴리싱`
- `인접 판정은 내 영역 세부장르의 neighborIds·parentIds에 든 장르만 본다(한 방향). neighborIds는 유사도 상위 목록이라 대칭이 아니다`
- `아카이브 0건이면 모든 세부장르를 인접 미개척(연결된 내 장르 없음)으로 판정하므로 '내 주변만'에서도 전부 보인다. 지도에 없는 장르 ID를 가진 항목은 판정에서 무시한다`
- `Shared 시트 해석: 대표작은 그 장르 항목 중 평점이 가장 높은 하나(같으면 청취일 최신), 최근 메모는 메모가 있는 가장 최근 항목의 메모. 공유 계보는 이 장르의 parentIds 중 내 영역 세부장르도 가진 계보, 연결된 내 세부장르는 판정의 connectedMineIDs. 원거리 장르도 같은 미개척 시트(인접 근거 없음)를 쓴다`
- `지도 로딩 실패 문구는 정책에 없어 '지도를 불러오지 못했습니다.' + 다시 시도로 두었다 (OQ-MAP-001)`

### 변경 이력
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
