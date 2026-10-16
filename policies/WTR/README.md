# 🌦️ WTR (WeatherRecommendation - 날씨 추천) 정책 가이드

MusicSearch의 실시간 위치 기반 날씨 조회, OpenWeatherMap 8종 날씨 분류, 무드 태그 매핑, Last.fm/Spotify 트랙 큐레이션 및 감성 배경 이펙트 정책입니다.

---

## 1. 날씨 추천 핵심 사용자 흐름

```mermaid
flowchart TD
    subgraph 위치및날씨["1. 위치 및 날씨 조회"]
        A[날씨 탭 진입] --> B{위치 권한 확인<br/>WTR-001}
        B -- 거부 / 타임아웃 10초 --> C[에러 알럿 & Fallback 없음<br/>WTR-002]
        B -- 허용 --> D[OpenWeatherMap API 호출]
        D --> E[8종 날씨 분류 & 온도 매핑<br/>WTR-003]
        E --> F[배경 그라데이션 & 심볼 이펙트 연출<br/>WTR-008]
    end

    subgraph 큐레이션및보강["2. 음악 큐레이션 & 메타데이터 보강"]
        E --> G[날씨별 4~5개 무드 태그 중 무작위 1개 선정<br/>WTR-004]
        G --> H[Last.fm 추천 50곡 조회]
        H --> I[Spotify 최대 8개 병렬 앨범아트 보강<br/>WTR-005]
    end

    subgraph 캐시및인터랙션["3. 캐시 및 새로고침"]
        I --> J[인메모리 유지 & 자동 갱신 없음<br/>WTR-006]
        J --> K[당겨서 수동 새로고침 시에만 재호출]
        D & H -- 장애 발생 시 --> L[대체 큐레이션 없이 에러 알럿<br/>WTR-007]
    end
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **WTR-001** | 위치 권한/비동기 판정 | CoreLocation 권한 요청, 미결정 시 500ms 폴링, 타임아웃 10초 제한 | 거부 시 '위치 권한 필요' 알럿 | [상세보기](./WTR-001-location-permission-handling.md) |
| **WTR-002** | 위치 실패 Fallback 부재 | 권한 거부/GPS 실패 시 기본 도시(서울 등) 폴백 없이 즉시 에러 | '현재 위치를 찾을 수 없습니다.' 알럿 | [상세보기](./WTR-002-location-failure-no-fallback.md) |
| **WTR-003** | 8종 날씨 분류/온도 | OpenWeatherMap 8종 분류 매핑, 온도는 섭씨 정수(`\(Int)°`) 표기 | `서울 • 21°` 표기 | [상세보기](./WTR-003-weather-condition-and-temperature.md) |
| **WTR-004** | 무드 태그 랜덤 매핑 | 날씨별 4~5개 무드 태그 중 무작위 1개 채택 (기온/계절 미반영) | 맑음: pop/summer, 비: jazz/lofi 등 | [상세보기](./WTR-004-weather-to-mood-tag-random-mapping.md) |
| **WTR-005** | 트랙 수신 및 보강 | Last.fm 50곡 전량 수신 후 Spotify 최대 8개 병렬 앨범아트 보강 | 50곡 순차적 메타데이터 주입 | [상세보기](./WTR-005-track-fetch-and-metadata-enrichment.md) |
| **WTR-006** | 캐시 및 갱신 주기 | 화면 진입 시 기존 곡 유지, 백그라운드 자동 갱신(TTL) 없음 | 당겨서 수동 새로고침 시 갱신 | [상세보기](./WTR-006-cache-policy-and-no-auto-refresh.md) |
| **WTR-007** | 에러 시 대체 큐레이션 | 날씨/네트워크 장애 시 대체 플레이리스트 없이 빈 화면 차단 | '날씨 추천을 불러오지 못했습니다.' 알럿 | [상세보기](./WTR-007-error-handling-no-fallback-curation.md) |
| **WTR-008** | 배경 그라데이션/심볼 | 날씨 상태별 배경 그라데이션(0.5초 전환) & iOS 17 심볼 애니메이션 | 맑음: sun pulse, 비: rain variable | [상세보기](./WTR-008-background-gradient-and-symbol-effects.md) |
| **WTR-009** | 미사용 컴포넌트 정리 | `eyebrowLabel`, `heroTitleLabel` 등 빈 라벨이 차지하는 마진 정리 | 향후 텍스트 바인딩 또는 제거 대상 | [상세보기](./WTR-009-unused-ui-components-cleanup.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-WTR-001] 위치 권한 미결정 시 무한 폴링 위험** ([WTR-001](./WTR-001-location-permission-handling.md) 관련): 권한 팝업을 띄운 채 방치할 때 무한 대기하지 않도록 타임아웃 제한 필요.
* ⚠️ **[OQ-WTR-002] 위치 거부 시 기본 도시 Fallback 부재** ([WTR-002](./WTR-002-location-failure-no-fallback.md) 관련): GPS 실패 시 서울 시청 등 기본 좌표로 대체 추천 제공 검토.
* ⚠️ **[OQ-WTR-003] 날씨 장르 랜덤 매핑 및 기온/계절 미반영** ([WTR-004](./WTR-004-weather-to-mood-tag-random-mapping.md) 관련): 영하 15도 겨울에 summer 추천이 뜨는 괴리 개선 및 큐레이션 일관성 검토.
* ⚠️ **[OQ-WTR-004] 50곡 전량 Spotify 8개 병렬 호출 부하** ([WTR-005](./WTR-005-track-fetch-and-metadata-enrichment.md) 관련): 캐러셀 노출 분량(10~20곡)만 우선 슬라이싱 보강하는 최적화 필요.
* ⚠️ **[OQ-WTR-005] 에러 시 대체 플레이리스트 부재** ([WTR-007](./WTR-007-error-handling-no-fallback-curation.md) 관련): 일시 장애 시 빈 화면 대신 Top Chart 등 대체 큐레이션 노출 제안.
