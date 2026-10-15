# WTR (WeatherRecommendation - 날씨 기반 추천) 정책 목록

현재 위치 날씨 데이터 수신, 날씨 상태 분류, 음악 무드 태그 매핑, 캐시 및 화면 인터랙션 관련 정책입니다.

| 정책 번호 | 상태 | 정책 제목 | 주요 근거 |
| :--- | :---: | :--- | :--- |
| **[WTR-001](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-001-location-permission-handling.md)** | 확정 | 위치 권한 요청 및 비동기 상태 판정 | `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/LocationRepositoryImpl.swift:42-102` |
| **[WTR-002](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-002-location-failure-no-fallback.md)** | 확정 | 위치 정보 실패 시 Fallback 부재 | `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/LocationRepositoryImpl.swift:50-63` |
| **[WTR-003](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-003-weather-condition-and-temperature.md)** | 확정 | OpenWeatherMap 8종 날씨 분류 및 온도 표기 | `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherAPI.swift:19-28` |
| **[WTR-004](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md)** | 확정 | 날씨 상태별 음악 무드 태그 무작위 매핑 | `MusicSearch/Features/WeatherRecommendation/Shared/Domain/Sources/WeatherTagMapper.swift:16-42` |
| **[WTR-005](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-005-track-fetch-and-metadata-enrichment.md)** | 확정 | 추천 트랙 수신 및 메타데이터 보강 | `MusicSearch/Features/TrackSearch/Shared/Data/Sources/TrackRepositoryImpl.swift:36-42` |
| **[WTR-006](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-006-cache-policy-and-no-auto-refresh.md)** | 확정 | 화면 캐시, 네트워크 캐시 및 갱신 주기 | `MusicSearch/Features/WeatherRecommendation/Feature/Sources/WeatherRecommendationInteractor.swift:56-101` |
| **[WTR-007](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-007-error-handling-no-fallback-curation.md)** | 확정 | 에러 발생 시 사용자 안내 및 대체 추천 부재 | `MusicSearch/Features/WeatherRecommendation/Shared/Domain/Sources/WeatherError.swift:20-35` |
| **[WTR-008](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-008-background-gradient-and-symbol-effects.md)** | 확정 | 날씨 상태별 배경 그라데이션 및 심볼 이펙트 | `MusicSearch/Features/WeatherRecommendation/Feature/Sources/Views/WeatherRecommendationViewController.swift:200-216, 244-311` |
| **[WTR-009](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-009-unused-ui-components-cleanup.md)** | 확정 | 미사용 UI 컴포넌트 잔재 정리 | `MusicSearch/Features/WeatherRecommendation/Feature/Sources/Views/WeatherRecommendationViewController.swift:46-70, 334-336` |
