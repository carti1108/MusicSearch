# [ADR-0002] 포트-어댑터 구조 및 Gradle 멀티모듈 채택

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-10-17 | `MusicSearch-Back` | [ADR-0001](./ADR-0001-bff-and-redis-cache.md), [WTR-003](../policies/WTR/WTR-003-weather-condition-and-temperature.md), [WTR-005](../policies/WTR/WTR-005-track-fetch-and-metadata-enrichment.md), [WTR-010](../policies/WTR/WTR-010-lastfm-track-normalization-and-identity.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md), [COM-006](../policies/COM/COM-006-external-api-timeout-and-retry.md) |

---

## 1. 배경
| 문제 | 내용 |
| :--- | :--- |
| **추천 소스 교체 예정** | 최종 목표는 외부 음악 API(Last.fm, Spotify 추천) 없이 공개 데이터셋과 자체 DB로 추천을 계산하는 것이다. 소스가 바뀌어도 나머지 코드는 바뀌지 않아야 한다. |
| **현재 코드의 결합** | 날씨 조회(`WeatherClient`)가 인터페이스 없는 구체 클래스이고, 도메인 모델과 외부 API 코드가 같은 패키지에 섞여 있다. 단일 모듈이라 어떤 코드든 어떤 라이브러리든 import할 수 있다. |
| **클라이언트와의 일관성** | iOS 앱(`MusicSearch`)은 Tuist로 Domain / Data / Feature를 모듈 분리하여, Domain이 네트워크 라이브러리를 import하지 못하도록 컴파일 단계에서 막고 있다. |

---

## 2. 결정
1. **포트-어댑터(헥사고날) 구조**를 채택한다. 도메인이 필요한 기능을 **포트(interface)**로 정의하고, 외부 API, 캐시, DB는 그 포트를 구현한 **어댑터**로 둔다.
2. **Gradle 멀티모듈 4개**로 나누어 의존 방향을 컴파일 단계에서 강제한다.

| 모듈 | 책임 | 의존 가능 | iOS 대응 |
| :--- | :--- | :--- | :--- |
| `:domain` | 모델, 포트, UseCase, 도메인 에러 | **없음** (순수 Kotlin. Spring, RestClient, Redis, Jackson 금지) | `Shared/Domain` |
| `:infrastructure` | 어댑터 (OpenWeatherMap, Last.fm, Spotify, Redis, 추후 DB), 외부 DTO, 외부 에러 → 도메인 에러 변환 | `:domain` | `Shared/Data` |
| `:api` | Controller, 요청/응답 DTO, 에러 응답 변환 | `:domain` | `Feature` |
| `:app` | Spring Boot 실행, 설정, **구현체 조립** | 전부 | `App/AppComponent` |

3. **포트에는 외부 서비스의 개념을 노출하지 않는다.** 추천 포트의 입력은 Last.fm의 "태그"가 아니라 **날씨 상황**이며, 태그 매핑과 벡터 계산은 각 어댑터 내부의 세부사항이다.
4. **어떤 어댑터를 쓸지는 `:app`의 설정값으로 결정**한다. (예: `curation.recommender: lastfm`)
5. **외부 에러는 어댑터에서 도메인 에러로 변환**한다. `:api`와 `:domain`은 HTTP 클라이언트 예외 타입을 모른다. (iOS의 `NetworkError` → `WeatherError` 변환과 같음)

---

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **계층형 (Controller → Service → Client)** | Spring 표준, 자료가 가장 많음 | Service가 외부 클라이언트 구체 클래스에 직접 의존하기 쉬워 소스 교체 시 Service까지 수정됨 |
| **단일 모듈 + 패키지 분리 (약속)** | 가장 단순 | 규칙을 강제할 수단이 없음 |
| **단일 모듈 + 패키지 분리 + ArchUnit** | 규칙을 테스트로 검사, 설정이 간단 | 위반을 테스트 실행 시점에야 발견하고, IDE가 금지된 클래스를 자동완성으로 계속 제안함 |
| **멀티모듈 + 포트-어댑터 (채택)** | 의존 방향을 컴파일러가 강제, iOS Tuist 구조와 같은 사고방식 | Gradle 설정과 계층 간 변환 코드가 늘어남 |

---

## 4. 트레이드오프
| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 추천 소스 교체 시 어댑터 **추가**와 설정 변경만으로 끝남. UseCase, Controller, 캐시는 그대로 |
| **얻는 것** | `:domain` 테스트가 Spring 없이 빠르게 실행됨 |
| **얻는 것** | iOS와 서버가 같은 아키텍처 언어(Domain, Repository, UseCase)를 씀 |
| **감수하는 것** | 모듈 수와 Gradle 설정, 계층 간 변환(매핑) 코드 증가 |
| **감수하는 것** | 구현체가 하나뿐인 포트가 생김 (성급한 추상화 위험) |
| **감수하는 것** | 기존 3-2 코드를 옮기는 초기 리팩터링 비용 |

---

## 5. 알려진 한계 및 향후 과제
- 데이터셋 기반 추천 어댑터는 ADR-0003에서 결정한다.
- `WTR-004` 정책 표와 iOS `WeatherTagMapper`의 태그 풀이 서로 달라 Phase 4 전에 정리가 필요하다.
- 정책 문서의 "구현 예정" 클래스명(`WeatherClient`, `LastFmClient`)은 리팩터링 후 어댑터 이름으로 갱신한다.
- 멀티모듈 규모의 적정성은 구조 전환 후 재검토한다.

---

<details>
<summary><b>🛠️ 구현 참고 (클릭하여 펼치기)</b></summary>

### 의존 방향
- `:api → :domain`, `:infrastructure → :domain`, `:app → :api, :infrastructure, :domain`, `:domain → (없음)`

### 기존 3-2 코드 이동 계획 (동작 변경 없음)
| 현재 | 이동 후 |
| :--- | :--- |
| `WeatherCondition` (+`@JsonValue`) | `:domain` `WeatherCondition` (JSON 표기는 `:api` 응답 DTO에서 담당) |
| `WeatherSummary` | `:domain` `Weather` |
| `WeatherClient` | `:infrastructure` `OpenWeatherMapWeatherRepository` (`:domain` 포트 `WeatherRepository` 구현) |
| `OpenWeatherResponse` | `:infrastructure` (외부 DTO) |
| `ExternalApiException` | `:domain` 도메인 에러 + 어댑터 내부 변환 |
| `ExternalApiProperties` | `:infrastructure` |
| `MusicSearchBackApplication`, `application.yml` | `:app` |

### 검증
- 리팩터링 전후로 기존 테스트 32건이 모두 통과해야 한다. Spring 컨텍스트가 필요한 테스트(타임아웃, 부팅)는 `:app`에 둔다.

### 변경 이력
- `2026-10-17 최초 작성 및 승인`
</details>
