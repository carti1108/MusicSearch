# MusicSearch 컨셉 피벗 명세 & 단계별 개편 계획 (Archive-First & 2D Genre Map)

- **작성일**: 2026-12-03
- **기준 커밋**: `d07888c`
- **상태**: 초안 (확정 전 검토용)

---

## 1. 컨셉 요약 및 Non-Goals

### 핵심 가치
- **아카이브 중심 (Archive-First)**: 사용자가 직접 들은 **곡과 앨범**을 단단하게 기록(세부장르 교정, 별점, 기준점 Anchor, 앨범 내 하이라이트 트랙, 감상 메모)한다.
- **능동적 취향 확장 (EverySound식 2D 장르 맵)**: 아카이브한 곡·앨범을 바탕으로 **무드(감정) 없는 순수 다계층 장르 그래프** 위에서 내 취향의 좌표와 밀도를 보고, 맞닿은 **미개척 인접 세부장르**를 직접 골라 30초 미리듣기(크레이트 청음) 후 내 아카이브에 편입한다.

### 명시적 Non-Goals
- "자동으로 알아서 추천 / 지금 상황에 좋을 노래" 같은 수동적 딸깍 추천
- 대중 인기 기반 `차트(CHT)` 및 일회성 무드 기반 `날씨 추천(WTR)`
- `genre-mood.json`·`weather-mood.json` 같은 주관적 감정 무드 벡터
- 우주·성좌·행성 같은 코스믹 비주얼 컨셉
- 유료 Apple Developer 계정이나 스트리밍 유료 SDK가 필수인 인앱 풀곡 재생(1차 범위 밖)

---

## 2. 아키텍처 변화 (As-Is → To-Be)

```mermaid
flowchart LR
    subgraph Archive["1. 아카이브 (홈 · 중심)"]
        A1["곡 / 앨범 통합 기록<br/>(앨범 ↔ 하이라이트 트랙)"]
        A2["기준점(Anchor) · 별점 · 메모"]
        A3["세부장르 확정<br/>(서버 제안 → 사용자 교정)"]
    end

    subgraph Map["2. 2D 장르 맵 (EverySound식)"]
        M1["2D 타이포그래피 공간 평면<br/>(Pan & Zoom)"]
        M2["내 영역(밀도) vs<br/>인접 미개척 세부장르"]
    end

    subgraph Crate["3. 장르 허브 & 크레이트 청음"]
        C1["대표 앨범 · 트랙 탐색"]
        C2["iTunes 30초 미리듣기 (COM-009)<br/>+ 외부 앱 열기 (SET-002)"]
    end

    Archive -->|"확정된 세부장르·밀도 반영"| Map
    Map -->|"인접 미개척 장르 선택"| Crate
    Crate -->|"마음에 든 곡·앨범 편입"| Archive
```

### 모듈·정책 존폐 매트릭스

| 영역 | 기존 (`d07888c`) | 개편 방향 | 비고 |
| :--- | :--- | :--- | :--- |
| `Features/Chart` (`CHT`) | 포디움·랭킹 차트 | **제거 / 정책 폐기** | 대중 인기 중심, 컨셉 불일치 |
| `Features/WeatherRecommendation` (`WTR`) | GPS 날씨 → 무드 추천 | **제거 / 정책 폐기** | 상황별 딸깍 추천, 컨셉 불일치 |
| `Features/Archive` (`ARC`) | 곡 단위, 13종 평면 장르 | **핵심 확장 (홈 탭 승격)** | 곡+앨범 연결 모델, 기준점(Anchor), 서버 세부장르 연동 |
| `Features/MusicDigging` (`DIG`) | 시드 곡 연쇄 캐러셀 | **장르 허브·크레이트 모듈로 통합/재편** | 2D 장르 맵에서 진입하는 능동 탐험 흐름 |
| `Features/TasteMap` *(신규)* | 없음 | **신규 모듈 (`MAP`)** | EverySound식 2D 공간 좌표·타이포그래피 맵 |
| `Features/TrackSearch` (`SRC`) | 트랙 검색 → 디깅 | **곡·앨범 통합 검색 → 아카이브 기록** | 아카이브 입력의 진입점 역할 |
| `Core/Audio` (`COM-009`), `Settings` (`SET-002`) | 30초 미리듣기, 음악 앱 선택 | **유지 및 재사용** | 크레이트 1탭 재생 추가, 비용 0원 유지 |
| `Back` 추천 엔진 (`REC-001`) | 장르+무드+날씨 추천 | **무드/날씨 제거 → 순수 장르 그래프 + 2D 좌표 + 크레이트 API** | `genre-taxonomy.json`(472줄)·`seed-artists.json`(4,505줄) 자산 계승 |

---

## 3. 핵심 데이터 모델 (To-Be)

### 3.1 백엔드: 순수 장르 그래프 & 2D 좌표 (`Back`)
기존 `weather-mood.json`, `genre-mood.json`을 제거하고 `genre-taxonomy.json`을 다계층 그래프로 확장한다.

- **GenreNode**:
  - `id` (정규화 슬러그, 예: `dub-techno`)
  - `displayName` (예: `Dub Techno`)
  - `parentIds: List<String>` (계보/뿌리, 예: `["dub", "techno"]`)
  - `categoryId: String` (대분류, 예: `electronic`)
  - `relatedIds: List<String>` (명시적 인접/융합 관계)
- **2D 좌표 & 인접도 자동 산출 (무드 0%)**:
  - 서버 기동 시 **장르 그래프 거리(계층·파생·융합)** + **`seed-artists.json` 아티스트 공출현(Co-occurrence) & `related` 연결망**으로 세부장르 간 유사도 행렬을 계산한다.
  - 차원 축소(MDS/PCA)로 각 세부장르의 정규화 2D 좌표 `(x, y)`와 상위 인접 세부장르 목록(`neighbors`)을 산출해 메모리에 캐싱한다.
  - 추후 수백 개 세부장르로 확장 시 MusicBrainz/Wikidata 오픈 계보 데이터에서 1회성 초안을 추출해 사전에 편입한다.

### 3.2 백엔드 API 계약 (신규/개편)

| Method & Path | 용도 | 주요 응답 |
| :--- | :--- | :--- |
| `GET /api/v1/genres/map` | 2D 장르 맵 전체 좌표·계층·인접 목록 조회 | `nodes[{ id, name, category, x, y, parentIds, neighborIds }]` |
| `GET /api/v1/genres/{genreId}/crate?app=spotify` | 특정 세부장르의 크레이트(대표 앨범·트랙, 30초 미리듣기/앱 링크 포함) | `genre`, `relatedGenres`, `albums[]`, `tracks[]` |
| `POST /api/v1/genres/suggest` | 곡/앨범 아카이브 시 세부장르 자동 제안 (`catalog.db` → `seed-artists` → iTunes 장르) | `suggestedGenres[]`, `parentCategories[]` |
| `GET /api/v1/search/catalog?q=...&type=all\|album\|track` | 아카이브 기록용 곡·앨범 통합 검색 | `albums[]`, `tracks[]` |

*(기존 `GET /api/v1/curation/weather` 제거)*

### 3.3 iOS: 앨범-트랙 연결 아카이브 모델 (`Features/Archive`)
현재 `ArchivedTrack` 단독 모델을 **곡·앨범 공존 + 연결 모델**로 확장한다.

- **`ArchivedItem` (또는 `ArchivedAlbum` + `ArchivedTrack` 연결)**:
  - `id: UUID`, `kind: .track | .album`
  - `platformIDs: [String: String]` (iTunes/Spotify ID)
  - `title`, `artist`, `releaseDate`, `coverImageData`
  - `subgenres: [String]` (서버 제안 후 사용자가 수정·확정한 세부장르 ID 목록)
  - `customTags: [String]` (기존 `ARC-017` 유지)
  - `rating: Double`, `memo: String?`, `listenDate: Date`
  - `isAnchor: Bool` (**세부장르 대표 기준점 지정**)
  - `albumId: UUID?` (앨범에 속한 하이라이트 트랙인 경우 부모 앨범 참조)
  - `highlightTrackTitles: [String]` (앨범 아카이브 시 수록곡 중 하이라이트 지정)
- **재생 전략**:
  - 인앱 30초 청음: `AudioPreviewService` (`COM-009`, iTunes Search API, 무비용·무인증) — 롱프레스 + 1탭 재생 버튼 병행
  - 풀곡 감상: `SET-002` 설정 앱(Spotify / Apple Music / 추후 YouTube Music) 딥링크

---

## 4. 단계별 개편 실행 계획 (Phased Roadmap)

> **작업 환경 고려**: Windows에서 `Docs/`와 `Back/`(`Phase 0 ~ Phase 1`)을 먼저 구현·테스트(`./gradlew test`)하고, Mac에서 iOS(`Phase 2 ~ Phase 4`, `tuist generate` / `tuist test`)를 이어서 작업하는 순서가 가장 효율적입니다.

### Phase 0: 문서·정책 SSOT 정리 (`Docs/`) — 완료 (2026-12-03)
- [x] `Docs/policies/CHT/`, `Docs/policies/WTR/` 전수 폐기(23건) 및 `Docs/policies/README.md`·`open-questions.md`·`CHANGELOG.md` 갱신
- [x] `Docs/policies/REC/REC-001` 개정 (무드·날씨 제거, 순수 장르 그래프·2D 좌표 산출 규칙 반영)
- [x] `Docs/policies/ARC/ARC-015` 개정 및 `ARC-019` 신설 (앨범-트랙 연결 모델, `isAnchor`, 서버 세부장르 제안·교정 규칙)
- [x] `Docs/policies/MAP/MAP-001`, `MAP-002` 신설 (2D 장르 맵, 내 영역/인접 미개척 판정, 크레이트 청음)
- [x] `Docs/adr/ADR-0014`, `ADR-0015`, `ADR-0016` 작성 (`carti-RIBs-Swift` 크로스플랫폼 공유 스택 + iOS SwiftUI·UIKit 혼용 + `Back/` 슬림화)

### Phase 1: 백엔드 순수 장르 그래프 & 2D 맵·크레이트 API (`Back/`) — Windows 작업 가능
- [ ] 날씨 추천(`WeatherCurationController`, `CatalogWeatherRecommender`, `weather-mood.json`, `genre-mood.json`) 제거
- [ ] `genre-taxonomy.json`에 다계층 계보(`parentIds`) 및 인접/융합(`relatedIds`) 구조 도입
- [ ] 순수 장르 그래프 + 아티스트 공출현 기반 유사도 계산기 & 2D 좌표 산출기(MDS/PCA) 구현 + 단위 테스트
- [ ] `GET /api/v1/genres/map`, `GET /api/v1/genres/{genreId}/crate`, `POST /api/v1/genres/suggest` 엔드포인트 구현 및 `./gradlew test` 검증

### Phase 2: `carti-RIBs-Swift` 공유 패키지 구축 (`Shared/`) — Windows에서 `swift build && swift test` 가능
- [ ] `TodoModular` µFeature 패턴으로 `Shared/` 패키지 생성 (`Core`·`Data`·`FeatureArchive*`·`FeatureTasteMap*`·`FeatureSearch*`·`AppRoot`)
- [ ] 곡·앨범 연결 아카이브 도메인 모델, 2D 장르 맵 3단계 위계 판정 로직, `HTTPTransport` 기반 `Back/` API 클라이언트 + 로컬 정적 폴백 구현 및 단위 테스트

### Phase 3: iOS 1차 앱 완성 (`iOS/` — `RIBsSwiftUI` + `RIBsUIKit` 적재적소 혼용) — Mac 작업
- [ ] `Shared` RIB 트리에 `RIBsSwiftUI`(아카이브 폼·시트·카드) 및 `RIBsUIKit`(2D Pan/Zoom 타이포그래피 장르 맵, 기존 재사용 뷰 이식) 연결
- [ ] 기존 `AudioPreviewService`(`COM-009`) 및 `MusicApp`(`SET-002`) 이식
- [ ] 기존 `MusicSearch/`의 `Chart`·`WeatherRecommendation`·TCA 의존성 정리

### Phase 4: 멀티플랫폼 확장 & 폴리싱 (후속)
- [ ] `Web`(`RIBsWeb` + Wasm/React) · `Android`(`RIBsAndroid` + Compose) 셸 연결 및 멀티플랫폼 아카이브 동기화 API 완성
- [ ] 시각 디자인·타이포그래피 폴리싱 (디자인 시스템 토큰 반영)
- [ ] MusicBrainz/Wikidata 기반 세부장르 사전 대량 확장
- [ ] 외부 음악 앱(Spotify 등) 라이브러리 가져오기(Import → 선별 아카이브)
- [ ] (선택) Apple Developer 계정 확보 후 MusicKit 인앱 풀곡 재생 옵션 추가

---

## 5. 다음 착수 시 확인할 사항
- **Phase 0(정책·ADR 정리)** 부터 바로 시작할지, 아니면 **Phase 1(백엔드 장르 그래프·2D 좌표 프로토타입)** 을 먼저 만들어 좌표 품질을 눈으로 검증한 뒤 문서를 확정할지 선택하면 됩니다.
