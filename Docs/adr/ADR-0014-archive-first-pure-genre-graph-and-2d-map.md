# [ADR-0014] 아카이브 중심·무드 제거·순수 다계층 장르 그래프 및 2D 공간 맵 채택

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `부분 대체됨 (→ ADR-0023 2D 좌표 산출, ADR-0024 지도 표현)` | 2026-12-03 | `Back`, `Shared`, `iOS` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md), [MAP-002](../policies/MAP/MAP-002-subgenre-crate-listening-and-archiving.md), [ARC-015](../policies/ARC/ARC-015-predefined-genres-metadata-scope.md) |

---

## 1. 배경
- 기존 MusicSearch는 차트(`CHT`)·날씨 추천(`WTR`)·시드 디깅(`DIG`)이 탐색을 맡고 보관함(`ARC`)이 단발성 저장만 담당하는 단방향 구조였다.
- 대중 인기 차트와 날씨 기반 감정 무드 추천은 "지금 상황에 좋을 노래를 딸깍 추천받는다"는 수동적 소비에 가까워, "사용자의 취향을 더 깊고 단단하게 만든다"는 제품 방향과 충돌했다.
- `Back/`에는 이미 472줄 `genre-taxonomy.json`과 4,505줄 `seed-artists.json` 자산이 구축되어 있으나, 주관적 무드 표(`weather-mood.json`, `genre-mood.json`)에 묶여 장르 계보의 해상도를 충분히 살리지 못했다.

## 2. 결정
- **아카이브 중심 피벗**: 대중 차트(`CHT`)와 날씨·무드 추천(`WTR`)을 전면 폐기하고, 사용자 아카이브(`ARC`)를 앱의 중심축으로 삼는다.
- **무드 제거 및 순수 장르 그래프 강화**: `weather-mood.json`, `genre-mood.json`과 무드 벡터 코사인 계산을 제거한다. 대신 다계층 장르 그래프(`categoryId`, `parentIds`, `relatedIds`)와 아티스트 공출현(`seed-artists.json`)만으로 세부장르 간 유사도를 계산한다.
- **EverySound식 2D 공간 타이포그래피 맵**: 우주·행성 같은 코스믹 장식 없이, 차원 축소(MDS/PCA)로 자동 산출한 2D 좌표 위에 세부장르를 배치한다. 사용자의 로컬 아카이브와 결합해 내 영역(밀도)·인접 미개척·원거리 3단계로 표시하고, 미개척 인접 세부장르를 크레이트 청음으로 탐험해 아카이브에 편입하는 폐루프를 만든다.

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **무드 + 장르 혼합 유지** | 기존 `REC-001` 코드 변경 최소화 | 주관적 감정 태그가 장르 계보의 해상도를 흐리고, 배제하기로 한 "상황별 추천" 성격이 남음 |
| **계층형 그리드 / 우주 성좌 UI** | 그리드는 구현이 단순하고, 성좌는 비주얼 임팩트가 강함 | 코스믹 컨셉을 배제하기로 확정했고, 그리드는 대분류가 다른 인접 장르의 거리감을 표현하기 어려워 EverySound식 2D 공간 평면 채택 |
| **외부 온톨로지(MusicBrainz/Discogs) 실시간 의존** | 수천 개 세부장르 즉시 확보 | 노이즈·응답 지연 문제([ADR-0012](./ADR-0012-itunes-catalog-and-curated-music-dictionary.md))로 자체 사전 기반 + 필요 시 1회성 초안 추출 방식 유지 |

## 4. 결과 및 트레이드오프
- **얻는 것**: 날씨·무드 유지보수 부담이 사라지고, "아카이브 → 2D 취향 지도 → 인접 세부장르 크레이트 청음 → 아카이브 편입"이라는 선명한 제품 정체성이 확립된다.
- **감수하는 것**: 2D 맵의 설득력이 `genre-taxonomy.json`의 계보(`parentIds`·`relatedIds`)와 `seed-artists.json` 품질에 직접 좌우되므로 지속적인 사전 보강이 필요하다.
