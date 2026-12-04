# 🌦️ WTR (WeatherRecommendation - 날씨 추천) 정책 가이드 (폐기)

> [!WARNING]
> **도메인 전체 폐기 (2026-12-03)**: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗으로 `WTR-001`~`WTR-011` 전수 폐기되었습니다. 단, 곡 식별자 정규화(`WTR-010`)와 고른 앱 기준 링크·이미지 보강(`WTR-011`)의 공통 규칙은 [REC-001](../REC/REC-001-recommendation-engine.md)·[MAP-002](../MAP/MAP-002-subgenre-crate-listening-and-archiving.md)로 계승됩니다. ([ADR-0014](../../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md))

MusicSearch의 실시간 위치 기반 날씨 조회, OpenWeatherMap 8종 날씨 분류, 무드 태그 매핑, **BFF 단일 엔드포인트 기반 자체 추천 엔진 큐레이션(최대 20곡, Spotify 보강)과 서버 Redis 캐시**, 감성 배경 이펙트 정책입니다.

---

## 1. 날씨 추천 핵심 사용자 흐름

```mermaid
flowchart TD
    subgraph 클라이언트["1. iOS 클라이언트"]
        A[날씨 탭 진입] --> B{위치 권한 확인<br/>WTR-001}
        B -- 거부 / 타임아웃 10초 --> C[에러 알럿 & Fallback 없음<br/>WTR-002]
        B -- 허용 --> D[위경도로 BFF 1회 호출<br/>GET /api/v1/curation/weather<br/>WTR-005]
    end

    subgraph BFF서버["2. BFF 서버"]
        D --> E{Redis 격자 캐시 조회<br/>소수점 2자리 · TTL 30분<br/>장애 시 건너뜀 WTR-006}
        E -- Hit --> K[캐시된 날씨 요약 + 20곡 즉시 응답]
        E -- Miss --> F[OpenWeatherMap 호출 격자 좌표 사용<br/>8종 날씨 분류 & 온도 매핑<br/>WTR-003]
        F --> G[날씨 상태·기온·시간대 무드 규칙 표<br/>WTR-004]
        G --> H[자체 카탈로그 추천 최대 20곡<br/>REC-001 · 식별자 WTR-010]
        H --> I[고른 앱 기준 이미지·링크 보강<br/>못 찾은 곡도 유지 · 검색 링크 WTR-011]
        I --> J[Redis 저장 TTL 30분<br/>보강 0곡이면 5분 · 실패는 미저장 WTR-006]
        J --> K
    end

    subgraph 화면및에러["3. 화면 연출 및 에러"]
        K --> L[배경 그라데이션 & 심볼 이펙트 연출<br/>WTR-008]
        K --> M[화면 메모리 유지 & 당겨서 새로고침<br/>WTR-006]
        F & H -- 장애 발생 시 --> N[에러 code · message 응답 COM-008<br/>대체 큐레이션 없이 알럿 WTR-007]
    end
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **WTR-001** | 위치 권한/비동기 판정 | CoreLocation 권한 요청, 미결정 시 500ms 폴링, 타임아웃 10초 제한 | 거부 시 '위치 권한 필요' 알럿 | [상세보기](./WTR-001-location-permission-handling.md) |
| **WTR-002** | 위치 실패 Fallback 부재 | 권한 거부/GPS 실패 시 기본 도시(서울 등) 폴백 없이 즉시 에러 | '현재 위치를 찾을 수 없습니다.' 알럿 | [상세보기](./WTR-002-location-failure-no-fallback.md) |
| **WTR-003** | 8종 날씨 분류/온도 | 서버가 OpenWeatherMap 8종 분류를 수행, 온도는 섭씨 소수로 전달하고 클라이언트가 정수(`\(Int)°`)로 표기 | `서울 • 21°` 표기 | [상세보기](./WTR-003-weather-condition-and-temperature.md) |
| **WTR-004** | 날씨 무드 규칙 표 | 날씨 상태 8종 + 기온 구간(5℃ 미만, 5~15℃, 15~25℃, 25℃ 이상) + 시간대 무드의 합(음수 허용, 0 미만은 0), 무작위 없음 | 같은 조건이면 같은 무드 | [상세보기](./WTR-004-weather-to-mood-tag-random-mapping.md) |
| **WTR-005** | BFF 단일 엔드포인트 수신 | 클라이언트 1회 호출(`app` 포함), 서버가 자체 카탈로그에서 최대 20곡 추천 후 고른 앱 기준 보강 | 날씨 요약 + 정제된 20곡 단일 응답 (스키마 명시, 실패는 COM-008) | [상세보기](./WTR-005-track-fetch-and-metadata-enrichment.md) |
| **WTR-006** | 서버 캐시 및 격자화 | GPS 소수점 2자리 격자 키(십진 기준 HALF_UP, 외부 API 호출에도 사용), Redis TTL 30분(보강 0곡이면 5분), Redis 장애 시 캐시 없이 응답, 키에 음악 앱 포함, 디깅 캐시도 같은 규칙(`curation:similar:v2`), 화면 자동 갱신 없음 | 캐시 유효 30분간 새로고침해도 동일 결과 | [상세보기](./WTR-006-cache-policy-and-no-auto-refresh.md) |
| **WTR-007** | 에러 시 대체 큐레이션 | 날씨/네트워크 장애 시 대체 플레이리스트 없이 빈 화면 차단 | '날씨 추천을 불러오지 못했습니다.' 알럿 | [상세보기](./WTR-007-error-handling-no-fallback-curation.md) |
| **WTR-008** | 배경 그라데이션/심볼 | 날씨 상태별 배경 그라데이션(0.5초 전환) & iOS 17 심볼 애니메이션 | 맑음: sun pulse, 비: rain variable | [상세보기](./WTR-008-background-gradient-and-symbol-effects.md) |
| **WTR-009** | 미사용 컴포넌트 정리 | `eyebrowLabel`, `heroTitleLabel` 등 빈 라벨이 차지하는 마진 정리 | 향후 텍스트 바인딩 또는 제거 대상 | [상세보기](./WTR-009-unused-ui-components-cleanup.md) |
| **WTR-010** | 추천 곡 식별자 | ISRC 우선 id(`isrc:`), 없으면 정규화 키(`key:곡명\|아티스트`), 20곡 이하 허용, 0곡이면 실패(캐시 안 함) | 요청마다 같은 곡은 같은 id | [상세보기](./WTR-010-lastfm-track-normalization-and-identity.md) |
| **WTR-011** | 곡 이미지·링크 보강 | 고른 앱의 어댑터로 이미지·곡 링크, 없으면 검색 링크. 이미지는 선택 값(못 찾은 곡도 응답). Spotify는 첫 결과 채택·0건이면 제목 꼬리 떼고 재검색·3초 상한 | 이미지 없는 곡은 플레이스홀더, 곡 수는 그대로 | [상세보기](./WTR-011-spotify-metadata-enrichment.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-WTR-001] 위치 권한 미결정 시 무한 폴링 위험** ([WTR-001](./WTR-001-location-permission-handling.md) 관련): 권한 팝업을 띄운 채 방치할 때 무한 대기하지 않도록 타임아웃 제한 필요.
* ⚠️ **[OQ-WTR-002] 위치 거부 시 기본 도시 Fallback 부재** ([WTR-002](./WTR-002-location-failure-no-fallback.md) 관련): GPS 실패 시 서울 시청 등 기본 좌표로 대체 추천 제공 검토.
* ✅ **[OQ-WTR-003] 날씨 장르 랜덤 매핑 및 기온/계절 미반영 — 해소됨 (2026-10-25)** ([WTR-004](./WTR-004-weather-to-mood-tag-random-mapping.md) 관련): 기온 구간·시간대를 포함한 무드 규칙 표로 개정.
* ✅ **[OQ-WTR-004] 50곡 전량 Spotify 8개 병렬 호출 부하 — 해소됨** ([WTR-005](./WTR-005-track-fetch-and-metadata-enrichment.md) 관련): BFF 도입으로 정제 곡 수를 20곡으로 축소하고 서버가 보강을 수행.
* ⚠️ **[OQ-WTR-005] 에러 시 대체 플레이리스트 부재** ([WTR-007](./WTR-007-error-handling-no-fallback-curation.md) 관련): 일시 장애 시 빈 화면 대신 Top Chart 등 대체 큐레이션 노출 제안.
