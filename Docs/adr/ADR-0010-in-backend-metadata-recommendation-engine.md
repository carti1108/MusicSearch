# [ADR-0010] 백엔드(Kotlin) 내장 곡 메타데이터 추천 엔진, Last.fm 제거

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` (카탈로그 구축 방식은 [ADR-0011](./ADR-0011-discogs-dump-catalog-import.md)로 보완) | 2026-10-25 | `Back` (`:domain`, `:infrastructure`, `:app`, `:api`) | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [WTR-004](../policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md), [WTR-005](../policies/WTR/WTR-005-track-fetch-and-metadata-enrichment.md), [WTR-006](../policies/WTR/WTR-006-cache-policy-and-no-auto-refresh.md), [WTR-010](../policies/WTR/WTR-010-lastfm-track-normalization-and-identity.md), [DIG-001](../policies/DIG/DIG-001-seed-based-recursive-digging.md) |

---

## 1. 배경
[ADR-0003](./ADR-0003-custom-recommendation-engine.md)은 Python FastAPI 로컬 서버, Gemini 무드 증폭, iOS의 1.5초 Last.fm 폴백을 채택했지만 구현되지 않았습니다. 그 사이 상황이 바뀌었습니다.

1. **Last.fm 결과가 불안정합니다.** 날씨 추천(`tag.gettoptracks`)과 디깅(`track.getsimilar`) 모두 결과 품질이 나빠, 폴백으로도 남길 가치가 없다고 판단했습니다.
2. **백엔드가 이미 있습니다.** Kotlin/Spring Boot BFF가 날씨 조회, Spotify 보강, Redis 캐시, 오류 규격을 갖추고 있습니다([ADR-0001](./ADR-0001-bff-and-redis-cache.md), [ADR-0002](./ADR-0002-ports-and-adapters-multi-module.md)). 서버를 하나 더 두면 같은 흐름을 두 번 만들어야 합니다.
3. **Spotify 데이터로 카탈로그를 만들 수 없습니다.** 2026년 2월 개편으로 track `popularity` 필드가 없어졌고, 약관상 Spotify 메타데이터를 DB로 쌓아 둘 수 없습니다.

## 2. 결정
1. **추천 엔진을 `Back/` 안에 둡니다.** 알고리즘(벡터화, 유사도, 점수, 선택)은 `:domain`의 순수 Kotlin이고, 데이터(카탈로그 저장소, 표 파일, Apple, MusicBrainz)는 모두 `:domain` 포트 뒤의 `:infrastructure` 어댑터입니다. 구현체는 `:app`이 설정값으로 고릅니다.
2. **곡 메타데이터만 씁니다.** 장르(대분류 20개 안팎 + MusicBrainz 세부장르 2단 분류), 무드(대분류 × 무드 표 + 세부장르 예외), 아티스트, 발매일, 차트 순위를 씁니다. 오디오 분석은 하지 않습니다.
3. **날씨 → 무드는 직접 만든 규칙 표입니다.** LLM은 같은 포트의 대체 구현체로만 나중에 추가할 수 있습니다.
4. **카탈로그는 직접 수집합니다.** Apple Music 차트 RSS와 iTunes Search로 곡을 모으고(해외 우선), MusicBrainz로 장르를 붙이고, 차트 순위 기록으로 인기도를 만듭니다. 저장은 1차로 SQLite 파일이며 `TrackCatalog` 포트 뒤에 둡니다. 요청은 메모리 불변 스냅샷으로 처리합니다.
5. **Last.fm을 백엔드에서 완전히 지웁니다.** 폴백도 두지 않습니다. 실패하면 기존 오류 경로(`TRACKS_UNAVAILABLE`)로 끝냅니다.
6. **디깅은 백엔드 API(`GET /api/v1/curation/similar`)로 제공합니다.** iOS 전환은 #7에서 합니다.

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **Python FastAPI 별도 서버 (ADR-0003)** | 데이터 과학 라이브러리가 풍부함 | 서버가 둘이 되어 캐시·보강·오류 규격을 다시 만들어야 함. 메타데이터 기반 희소 벡터 계산은 Kotlin으로 충분함 |
| **오디오 분석 (미리듣기 음원 특징 추출)** | 장르 태그 없이도 음색으로 유사도 계산 | Apple 미리듣기 음원은 다운로드·저장 금지(약관). 5만 곡 분석 비용도 큼 |
| **Gemini로 날씨 → 무드 생성 (기본값)** | 문맥을 유연하게 해석 | 호출마다 출력이 달라짐. Last.fm을 끊은 이유가 결과 불안정이므로 기본값에서 제외. 무료 한도 초과 대응도 필요해짐 |
| **Last.fm을 폴백으로 유지** | 카탈로그가 빌 때도 결과가 나옴 | 폴백 결과도 품질이 나빠 의미가 없음. 경로가 둘이면 결과를 설명하기 어려움 |
| **Spotify로 카탈로그·인기도 구성** | 이미 연동되어 있음 | `popularity` 필드 제거, 메타데이터 저장 금지(약관 IV.3) |
| **처음부터 PostgreSQL** | 운영 DB와 같은 기술 | 아직 운영 DB가 없음(#13). 개인 머신 전제라 SQLite 파일 하나로 충분하고, 포트 뒤에 두어 나중에 구현체만 교체 |

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 결과 근거를 설명할 수 있는 추천, 같은 입력에 안정적인 무드, 서버 하나로 운영, 데이터 출처·정책·API가 바뀌어도 해당 어댑터만 교체 |
| **감수하는 것** | 장르 분류·무드 표·날씨 규칙·시드 아티스트를 직접 만들고 다듬어야 함 |
| **감수하는 것** | 초기 적재가 MusicBrainz 초당 1회 제한 때문에 최소 14시간 걸림. 주 1회 수집이 필요 |
| **감수하는 것** | 장르 태그가 없는 곡은 추천 품질이 떨어짐. 장르 간 유사도(임베딩)는 2단계 과제 |
| **감수하는 것** | iOS 디깅은 #7 전까지 Last.fm 직접 호출이 남음 |

## 5. 아키텍처 다이어그램

```mermaid
flowchart LR
    subgraph domain
        WR[TrackRecommender<br/>날씨]
        SR[SimilarTrackRecommender<br/>디깅]
        ENG[벡터화 · 유사도 · 점수 · 선택]
        P[포트: TrackCatalog · TrackSource · GenreSource<br/>GenreTaxonomy · GenreMoodTable · WeatherMoodMapper]
    end
    subgraph infrastructure
        SQL[(SQLite 카탈로그)]
        AP[Apple 차트 RSS · iTunes]
        MB[MusicBrainz]
        FILE[표 파일 JSON]
    end
    WR --> ENG
    SR --> ENG
    ENG --> P
    SQL -.구현.-> P
    AP -.구현.-> P
    MB -.구현.-> P
    FILE -.구현.-> P
```

## 6. 관련 문서
- 설계: `Docs/superpowers/specs/2026-10-25-own-recommendation-engine-design.md`
- 이슈: carti1108/MusicSearch#14 (엔진), #7 (iOS 디깅 전환), #13 (PostgreSQL)
