# 2026-12-04 · 세부장르 크레이트 API (#25)

> 요약: `GET /api/v1/genres/{genreId}/crate?app=`를 만들었다. 세부장르 곡을 인기도 감쇄로 점수화해 아티스트당 2곡·최대 20곡과 대표 앨범 최대 10건을 돌려주고, 결과는 Redis에 fail-open으로 캐시한다. 백엔드 전체 테스트 254건 통과.

## 사용 도구
- Claude Code (Claude Opus 5.5), 스킬: `policy-manager`

## 요청
- 이슈 #25 진행. 크레이트 유스케이스, API(400/404/502 계약), Redis 캐시 연결.

## AI 산출물
- 도메인: `GetGenreCrateUseCase`(검증 → 장르 찾기 → 캐시 → 점수 `1 × (1 − 0.35 × 인기도)` → `TrackSelector`로 크레이트 순서 → 앞 20곡과 같은 순서의 고유 앨범 10건 → 곡·앨범 대표곡 한 번에 보강 → 저장), `GenreCrate`·`CrateAlbum`, `GenreCrateCache` 포트, `InvalidGenreIdException`·`GenreNotFoundException`
- 인프라: `RedisGenreCrateCache`(키 `crate:v1:{app}:{genreId}`), `CachedGenreCrateV1`
- API: `GenreCrateController`, 응답 `{genre, albums, tracks}`, `ApiError.GENRE_NOT_FOUND`(404)와 `InvalidGenreIdException` → 400 매핑
- 조립: `CurationConfiguration.getGenreCrateUseCase`
- 테스트 17건: 도메인 8, API 4, Redis 어댑터 3, 조립 1(기존 파일에 추가)
- 정책: COM-008(`GENRE_NOT_FOUND` 추가, 크레이트 400·502 조건), REC-001-D(곡 소속·대표 앨범 10건), MAP-002·REC-001 근거 코드, CHANGELOG

## 사람의 판단
- 정책에 없던 `GENRE_NOT_FOUND`를 COM-008에 추가하기로 했다.
- 대표 앨범은 크레이트 순서에서 처음 나온 순서로 최대 10건, 앨범 필드는 `id, title, artist, imageUrl`로 정했다.

## 검증
- 각 단계에서 테스트를 먼저 써서 컴파일 실패(RED)를 확인한 뒤 구현해 통과시켰다(GREEN).
- `./gradlew test`: 254건, 실패 0.

## 검증하지 못한 것
- 실제 서버와 Redis, 로컬 카탈로그로 호출해 보지 않았다. 이미 저장된 곡은 재수집 전까지 앨범 값이 없어 `albums`가 비어 나올 수 있다.
- 20곡 밖 앨범 대표곡까지 보강하므로 Spotify 호출이 요청당 최대 30곡이다(캐시 Miss 때만).

## AI의 오류와 정정
- 처음 쓴 "20곡 밖 앨범 대표곡 보강" 테스트는 앨범 10건이 모두 앞 20곡 안에 있어 의도한 경우를 확인하지 못했다. 앞 20곡에 앨범을 없애 21번째 곡만 앨범을 갖도록 고쳤다.

## 근거 링크
- Issue #25, 브랜치 `feat/genre-crate`
