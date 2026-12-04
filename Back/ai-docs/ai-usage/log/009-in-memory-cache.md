# 2026-12-04 · 응답 캐시 Redis → 인메모리 전환 (ADR-0017)

> 요약: 디깅·크레이트 응답 캐시를 Redis에서 서버 인메모리(Caffeine)로 바꾸고 Redis 의존성·설정·`docker-compose.yml`을 지웠다. 백엔드 전체 테스트 263건 통과, 재수집한 카탈로그로 서버를 띄워 크레이트·장르 제안·디깅 API를 실제로 호출해 확인했다.

## 사용 도구
- Claude Code (Claude Opus 5.5), 스킬: `docs:adr-manager`

## 요청
- "지금 구조에서 Redis로 얻는 이점이 뭘까" 질문 후, 인메모리 캐시로 바꾸기로 결정.

## AI 산출물
- ADR-0017 신설, ADR-0001 상태를 `대체됨 (→ ADR-0017, 캐시 부분)`으로, ADR 목록 갱신
- `TtlCache`(Caffeine, 항목별 TTL `Expiry`, 상한 1,000개, `Ticker` 주입), `InMemorySimilarTracksCache`, `InMemoryGenreCrateCache`. 도메인 캐시 포트는 그대로
- 삭제: `RedisJsonCache`, Redis 어댑터 2개, JSON 캐시 모양(`CachedTrack`, `CachedSimilarTracksV2`, `CachedGenreCrateV1`), Redis 테스트 3개(7건), `spring-boot-starter-data-redis`(infrastructure·app), yml `spring.data.redis`, `docker-compose.yml`
- 테스트 5건: TTL 만료(30분·5분), 읽기로 TTL이 늘지 않음·재저장 시 새 TTL, 상한 유지, 앱별 키 분리(디깅·크레이트). 조립 테스트는 인메모리 어댑터 주입을 확인하도록 변경

## 사람의 판단
- AI가 "날씨 제거 후 서버 한 대·Redis 영속 꺼짐이라 Redis 이점이 거의 없다"고 분석했고, 사람이 인메모리 전환을 결정했다.

## 검증
- 새 테스트가 컴파일 실패하는 것을 확인한 뒤(RED) 구현해 통과시켰다(GREEN).
- `./gradlew test`: 263건, 실패 0.
- 실제 서버(Docker 없이): `actuator/health` UP. 크레이트 `dream-pop` 200(앨범 10건 중 9건 이미지, 20곡), 같은 요청 두 번째 1.17초 → 0.005초. 디깅 0.74초 → 0.004초. 크레이트 400(`app=tidal`)·404(`GENRE_NOT_FOUND`), 장르 제안 곡·앨범 매칭 200, 깨진 JSON 400.

## 검증하지 못한 것
- 서버를 여러 대로 늘린 경우의 동작(인스턴스마다 캐시가 따로 생김)은 ADR-0017의 감수 항목으로 남겼다.

## AI의 오류와 정정
- `git rm`으로 캐시 파일을 모두 지우자 디렉터리가 사라져 새 파일 쓰기가 실패했다. 디렉터리를 다시 만들고 썼다.
- 처음 호출한 `french-house` 크레이트가 502여서 버그를 의심했지만, 그 장르는 카탈로그에 곡이 없어 정책대로 502였다. 곡이 있는 `dream-pop`으로 다시 확인했다.

## 근거 링크
- ADR-0017, 브랜치 `refactor/in-memory-cache`
