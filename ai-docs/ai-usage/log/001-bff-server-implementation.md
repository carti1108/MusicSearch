# 2026-10-16 ~ 2026-10-17 · BFF 서버 구현 (소급 기록)

> 요약: Kotlin/Spring Boot로 날씨 기반 곡 추천 BFF를 구현했다. 외부 API 3개(OpenWeatherMap, Last.fm, Spotify) 어댑터, Redis 캐시, 에러 응답 규격까지 만들었다.

## 사용 도구

Claude Code(Claude 데스크탑 앱). 세션 초반의 모델은 확인할 수 없다.

## 요청

iOS 앱이 여러 외부 API를 직접 호출하는 구조를 단일 BFF 호출로 바꾸는 서버를 만들어 달라고 요청했다. 정책을 먼저 정하고 코드는 나중에 쓰며, 구현할 때마다 백엔드 개념을 초심자 눈높이로 설명해 달라고 요청했다.

## AI 산출물

- Gradle 빌드, Spring Boot 진입점, Docker Compose(Redis), 외부 API 설정 주입과 키 검증
- OpenWeatherMap 날씨 클라이언트와 8종 날씨 분류
- 포트-어댑터 구조와 `domain` / `infrastructure` / `api` / `app` 멀티모듈 전환
- Last.fm 추천 어댑터와 곡 정제, Spotify 메타데이터 보강 어댑터와 토큰 관리
- 날씨 큐레이션 UseCase, Redis 캐시 어댑터(격자 좌표 키, 30분 TTL, fail-open)
- `GET /api/v1/curation/weather` 엔드포인트와 `{code,message}` 에러 응답 규격
- 위 코드별 단위 테스트(MockRestServiceServer, standalone MockMvc, 직접 만든 fake)

## 사람의 판단

- 처음 만든 골격을 stash로 보관하고 처음부터 다시 시작하기로 했다.
- Redis만 먼저 쓰고 PostgreSQL, MinIO는 필요할 때 추가하기로 했다.
- 코드 작성 중에 "정책이 우선이고 코드를 먼저 쓰지 말라"고 작업을 멈췄다.
- Last.fm 단계를 축소하자는 제안을 거부하고 전체 구현을 선택했다.
- 커밋 메시지를 먼저 보여 준 뒤 지시하면 커밋하도록 하고, 푸시는 직접 했다.

## 검증

- 단위 테스트와 빌드를 단계마다 실행했다.
- 실제 API 키로 서버를 띄워 호출했다.

## 검증하지 못한 것

- Spotify 토큰 발급의 `synchronized`가 JDK 21 가상 스레드를 고정(pinning)할 수 있다. 토큰 발급은 약 1시간에 한 번이라 영향이 작다고 보지만 측정하지 않았다.
- 부하 테스트는 하지 않았다.

## AI의 오류와 정정

- 모듈 전환 커밋에 새 모듈 파일이 빠져 있었고, 푸시 전에 amend로 바로잡았다.
- 테스트 코드에서 `@Nullable` 람다 인자 컴파일 오류가 났고 `requireNotNull`로 고쳤다.

## 근거 링크

커밋 `642c6bb`, `7733da2`, `33582d0`, `2b0b758`, `7df5387`, `2c73baf`, `aef1f41`, `39a62bd`, `453cf34`, `5268c98`
