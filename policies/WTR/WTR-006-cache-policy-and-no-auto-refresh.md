# [WTR-006] 서버 Redis 캐시, GPS 격자화 및 갱신 주기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정 (개정)` | BFF 캐시 (`WeatherCurationService`, 구현 예정), iOS `WeatherRecommendationInteractor` | `MusicSearch-Back`, `Features/WeatherRecommendation/Feature` | 2026-10-16 |

---

## 1. 정책 개요
BFF가 **위경도를 소수점 2자리 격자로 묶어 추천 결과를 Redis에 30분간 캐싱**하는 규칙과, iOS 화면의 인메모리 유지 및 당겨서 새로고침 규칙을 함께 정의합니다. 같은 생활권의 요청이 외부 API를 반복 호출하지 않도록 방어하고 응답 속도를 확보하는 것이 목적입니다.

---

## 2. 상세 규칙 및 기준
| 캐시 계층 | 캐시 전략 | 갱신 트리거 |
| :--- | :--- | :--- |
| **서버 Redis 캐시 (신규)** | 키 `curation:weather:{lat}:{lon}` (격자화된 값), 값은 날씨 요약 + 20곡, **TTL 30분** | TTL 만료 후 첫 요청이 Cache Miss가 되어 외부 API 호출로 재생성 |
| **GPS 격자화 (신규)** | 위경도를 **소수점 2자리(약 1.1km)** 로 `HALF_UP` 반올림하여 키 생성 (예: `37.5665 ➔ 37.57`). 격자화된 좌표는 캐시 키뿐 아니라 **OpenWeatherMap 등 외부 API 호출에도 사용** (같은 키는 항상 같은 결과, 정밀 위치를 제3자에 전달하지 않음) | 요청마다 적용 |
| **위경도 입력 검증 (신규)** | 위도 `-90 ~ 90`, 경도 `-180 ~ 180` 범위만 허용, 키 생성 이전에 검증 | 범위 위반 시 캐시 조회 없이 `400` 응답 |
| **화면 메모리 캐시 (유지)** | `currentTracks`가 있으면 화면 재진입 시 BFF 재호출 생략 | 당겨서 새로고침 (Pull-to-Refresh) 시에만 BFF 재호출 |
| **클라이언트 자동 갱신 주기 (유지)** | **없음 (0분)** | 앱 백그라운드 복귀나 시간 경과에 따른 자동 갱신 없음 |
| **클라이언트 네트워크 API 캐시 (폐기)** | WeatherAPI `.memory` / LastFMAPI `.disk` 직접 호출 경로 제거 | BFF 연동 시점에 제거 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 탭을 다른 곳으로 이동했다가 다시 날씨 탭으로 돌아와도 이전 추천 곡들이 즉시 노출됩니다. (기존 동작 유지)
- 사용자가 화면을 아래로 당겨 새로고침하면 BFF를 다시 호출하지만, **서버 캐시가 살아있는 30분 동안은 동일한 곡이 반환**됩니다.
- 같은 격자에서 30분이 지나 캐시가 만료된 뒤의 첫 요청에서만 [WTR-004](./WTR-004-weather-to-mood-tag-random-mapping.md)의 무작위 태그 선택이 다시 일어나 새로운 곡이 추천됩니다.
- 캐시 유효 시간 동안 실제 날씨가 바뀌어도 추천 결과에는 반영되지 않습니다. (허용된 트레이드오프)

---

## 4. 예외 및 연관 정책
- **예외 사항**: 위경도 범위 위반 요청은 캐시를 거치지 않고 `400`으로 즉시 거부합니다.
- **알려진 한계**: 같은 격자에 동시 요청이 몰려 Cache Miss가 겹치면 외부 API가 중복 호출될 수 있습니다. (캐시 스탬피드, ADR-0001 참조)
- **연관 정책 / 안건**:
- [WTR-004: 날씨 태그 매핑](./WTR-004-weather-to-mood-tag-random-mapping.md)
- [WTR-005: BFF 단일 엔드포인트 수신](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [CHT-002: 세그먼트 캐시 정책](../CHT/CHT-002-segment-cache-and-scroll-restore.md)
- [ADR-0001: BFF 서버 및 Redis 캐시 계층 채택](../../adr/ADR-0001-bff-and-redis-cache.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `BFF 구현 전 (정책 선행 등록)`
- 유지되는 기존 iOS 코드: `MusicSearch/Features/WeatherRecommendation/Feature/Sources/WeatherRecommendationInteractor.swift:56-101`
- 폐기 예정 기존 iOS 코드: `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherAPI.swift:35-37`

### 주요 값 및 원문 표현식
- `TTL 30분, 격자 정밀도 소수점 2자리(약 1.1km), 반올림 HALF_UP, 캐시 키 curation:weather:{lat}:{lon}, 클라이언트 자동 갱신 주기: 없음 (0분)`

### 검증 방법
- `BFF 단위 테스트 (Phase 6): 격자화 키 생성(경계값 반올림), 같은 격자 2회 요청 시 외부 API 1회 호출, TTL 만료 후 재생성`
- `통합 테스트 (Phase 6): MockMvc 기반 Cache Hit/Miss 및 400 응답 검증`

### 비고
- `당겨서 새로고침 시 캐시를 무시하는 refresh 파라미터는 현재 범위에서 제외 (ADR-0001 향후 과제)`
- `날씨 캐시를 추천 캐시와 분리하는 2단계 캐싱은 현재 범위에서 제외 (ADR-0001 참조)`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-16 BFF 도입으로 개정 (서버 Redis 30분 TTL 및 GPS 격자화 추가, 클라이언트 네트워크 캐시 폐기)`
- `2026-10-16 격자 좌표를 외부 API 호출에도 사용하도록 명시`
</details>
