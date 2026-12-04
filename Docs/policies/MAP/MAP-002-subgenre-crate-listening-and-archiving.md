# [MAP-002] 세부장르 크레이트(Crate) 청음 및 편입 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 장르 허브·크레이트 시트, 크레이트 API (`GET /api/v1/genres/{genreId}/crate`) | `Shared/Features/TasteMap`, `Core/Audio`, `Back` | 2026-12-03 |

---

## 1. 정책 개요
2D 장르 맵([MAP-001](./MAP-001-2d-spatial-genre-map.md))에서 선택한 세부장르의 대표 앨범·트랙을 **크레이트(Crate)** 형태로 청음하고, 마음에 든 작품만 사용자의 아카이브([ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md))에 직접 편입하는 규칙을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 및 기준 |
| :--- | :--- |
| **크레이트 구성** | `GET /api/v1/genres/{genreId}/crate?app={musicApp}`로 해당 세부장르의 대표 앨범·트랙 최대 **20건**(아티스트당 최대 **2건**, 인기도 감쇄 $\lambda=0.35$)을 조회한다 ([REC-001-D](../REC/REC-001-recommendation-engine.md)) |
| **인앱 30초 청음** | `COM-009`(iTunes Search API 30초 m4a 미리듣기, 무비용·무인증)를 사용한다. 크레이트 화면에서는 기존 롱프레스(Peek & Play) 외에 **재생 버튼 1탭 재생/정지**를 함께 지원한다 |
| **풀곡 감상 (외부 앱)** | 전곡 감상은 `SET-002`(고른 음악 앱: Spotify / Apple Music) 딥링크로 연결한다. 미리듣기 미지원 곡은 외부 검색 링크(음악 앱 또는 YouTube 검색)로 폴백한다 |
| **아카이브 편입** | 크레이트 항목에서 "아카이브하기"를 선택하면 해당 세부장르가 미리 채워진 기록 시트([ARC-015](../ARC/ARC-015-predefined-genres-metadata-scope.md), [ARC-019](../ARC/ARC-019-album-track-archive-and-anchor.md))가 열린다. 저장 완료 즉시 2D 맵에서 해당 세부장르가 **내 영역**으로 전환된다 |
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
- (구현 예정) `Shared/Features/TasteMap`, `Core/Audio`

### 주요 값 및 원문 표현식
- `최대 20건, 아티스트당 2건, λ 0.35, 30초 1탭/롱프레스 청음, 0건 시 TRACKS_UNAVAILABLE`

### 검증 방법
- `Phase 1(크레이트 다양성·0건 실패 테스트) · Phase 3(청음 배타성 및 편입 후 맵 전환 테스트)`

### 비고
- `WTR-010(식별자 정규화)·WTR-011(고른 앱 기준 링크/이미지 보강) 공통 규칙 계승`

### 변경 이력
- `2026-12-03 신설: 세부장르 크레이트 청음(30초 + 외부 앱) 및 아카이브 편입 규칙 수립 (ADR-0014, ADR-0015)`
</details>
