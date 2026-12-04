# 2026-12-04 · 날씨·무드 제거와 디깅 유사도 단순화 (#23)

> 요약: 폐기된 날씨 추천·무드 표·vibe 태그 코드와 리소스를 지우고, 디깅 유사도를 장르 0.75 + 가수 연결망 0.25로 바꿨다. 백엔드 전체 테스트 234건 통과(날씨·무드 테스트 98건 삭제).

## 사용 도구
- Claude Code (Claude Opus 5.5), 스킬: `policy-manager`, `core-dev:commit-rules`

## 요청
- 이슈 #23 진행. 날씨·무드 제거, `GET /api/v1/curation/similar`를 순수 장르 0.75 + 연결망 0.25로.

## AI 산출물
- 점수: `CatalogSimilarTrackRecommender`·`RecommendationSettings`(`relationWeightInSimilarity` 0.25, 무드 비중 삭제)·`TrackVectorizer`·`CatalogSnapshot`에서 무드 벡터 제거, 0.75/0.25 점수 검증 테스트 추가
- 삭제: domain `weather`, 날씨 UseCase·캐시 포트·좌표, `CatalogWeatherRecommender`, `GenreMoodTable`, `WeatherMoodMapper`, `TrackRecommender` / infrastructure `weather`, 무드·날씨 표 어댑터, 날씨 Redis 캐시 / api 날씨 컨트롤러·`api/weather` / app 날씨 빈·`curation.recommender`·`weather:` 설정, `genre-mood.json`, `weather-mood.json`, `.env.example`의 OpenWeather 키
- 이동: 디깅이 쓰던 공용 타입을 날씨 파일에서 분리(`TrackResponse.kt`, `CachedTrack.kt`, `FindSimilarTracksUseCase.TRACK_LIMIT`)
- vibe 폐기: `ArtistProfile`·`SeedArtistsTable`·수집기에서 제거, `seed-artists.json`의 `vibes` 키 241개 삭제, 남아 있으면 기동 실패하는 테스트
- 테스트 전환: `ApiWiringTests`·`CurationWiringTests`·`RedisFailOpenTests`를 디깅 경로로, 날씨 Redis 통합 테스트 삭제
- 정책: REC-001-G 신설(디깅 0.75/0.25, 시드 해석), REC-001 3절 vibe 제거, COM-008 두 코드 폐기, DIG-001 참조 번호, CHANGELOG

## 사람의 판단
- iOS가 아직 날씨 API를 호출하지만 백엔드에서 지금 제거하기로 했다(iOS 정리는 후속).
- vibe는 목록을 옮기지 않고 폐기하기로 했다(AI 권장은 장르 사전으로 이동이었음).

## 검증
- 새 점수 테스트를 먼저 실패시킨 뒤(RED) 구현해 통과시켰다(GREEN).
- `./gradlew test`: 234건, 실패 0.
- `grep`: Back 코드에서 weather·mood·vibe·openweather 참조 0건(폐기된 `vibes` 키를 거부하는지 확인하는 테스트 2곳만 남김).

## 검증하지 못한 것
- 로컬 카탈로그 DB에 vibe 장르가 든 곡이 6,641건 있다. 가수 검색으로 다시 받은 곡은 재수집 때 사라지지만, 차트로만 받은 곡은 남는다. 재수집은 하지 않았다.
- iOS 앱의 날씨 섹션은 이 변경이 배포되면 서버 오류를 보인다.

## AI의 오류와 정정
- PR #28 병합 직후 원격을 다시 받지 않고 `origin/main`에서 브랜치를 따서 #22 변경이 빠진 기준에서 시작했다. 작업 전 발견해 최신 `origin/main`으로 맞췄다.
- 디깅 캐시가 날씨 캐시 파일의 곡 타입을, 디깅 UseCase가 날씨 UseCase의 상수를 빌려 쓰고 있어 삭제 후 컴파일이 깨졌다. 각각 별도 파일과 디깅 UseCase로 옮겼다. 캐시 JSON 모양은 같아 키 버전은 올리지 않았다.

## 근거 링크
- Issue #23, 브랜치 `feat/remove-weather-mood`
