# 맥 시뮬 확인 인수인계 (2026-10-27)

브랜치 `feat/own-recommendation-engine`. 맥에서 `git pull --rebase`로 시작한다.

> **2026-10-27 맥 세션 결과**: 아래 "iOS 작업" 1~5 완료. 다음은 백엔드 이미지 누락 → [2026-10-27-backend-artwork-matching-handoff.md](./2026-10-27-backend-artwork-matching-handoff.md)

## 이번에 바뀐 것 (Windows 세션)

1. **카탈로그를 iTunes 수집 + 가수 사전으로 전환** (REC-001, ADR-0012)
   - Discogs·MusicBrainz 제거. 가수 사전 1차(핵심 5개 씬 241명) → 7,005곡.
   - 디깅 유사도에 가수 연결망(0.55 장르·결 / 0.25 무드 / 0.20 연결망), 날씨 기온 4구간·음수 가중치(WTR-004).
   - 후보 100곡은 가수당 5곡까지. 한국 가수도 iTunes `us` 스토어에서 찾는다(kr은 곡 검색 0건).
2. **고른 음악 앱 기준 이미지·링크** (SET-002 신설, WTR-011 개정, ADR-0013)
   - 요청에 `app=spotify|apple-music` (생략 시 `spotify`, 모르는 값은 400 `INVALID_REQUEST`).
   - **이미지를 못 찾은 곡도 응답에 남는다**(이미지 null). 2026-10-26의 "Spotify 미일치 곡 제외"는 폐기.
   - 응답 곡에 `link: {url, kind: "track"|"search"}` 추가. 곡을 못 찾으면 그 앱의 검색 링크.
   - `spotifyUrl`은 **전환용으로 유지**(app=spotify이고 곡 링크를 찾았을 때만 값). iOS가 `link`로 옮기면 뺀다.
   - 이미지 출처는 앱별 어댑터. `spotify.enrichment-enabled: false`로 Spotify 보강을 끌 수 있다.
   - 캐시 키에 앱 포함(날씨 `curation:weather:v3:{app}:…`, 디깅 `curation:similar:v2:{app}:…`).

## 맥에서 서버 띄우기

1. **카탈로그 DB**: git에 없다. Windows의 `~/.musicsearch/catalog.db`(7,005곡)를 맥의 같은 경로로 복사하거나, 맥에서 수집을 다시 돌린다(약 18분, 수집 중에는 Gradle 빌드·테스트 금지).
2. `.env`(Spotify·OpenWeatherMap 키)를 준비한 뒤 `Back/`에서 `./gradlew :app:bootRun`.
3. 빠른 확인: `curl "localhost:8080/api/v1/curation/weather?lat=37.5665&lon=126.978"` → 20곡, 일부 곡은 `imageUrl: null`, `link.kind: "search"`.

Windows 실측(2026-10-27): 날씨 spotify 20곡 중 이미지 17·검색 링크 3, apple-music 20곡 모두 검색 링크, 디깅(밤편지) 20곡 중 이미지 17.

## 시뮬에서 볼 것 (iOS 수정 전, 현재 앱 그대로)

- [ ] 날씨 추천에 이미지 없는 곡이 기본 플레이스홀더로 자연스럽게 보이는가 (곡 수는 20곡)
- [ ] 이미지 없는 곡을 탭하면 무엇이 열리는가. `spotifyUrl`이 null이라 `FetchTrackDeepLinkUseCase`가 `musicAppService.fetchDeepLink`(앱의 Spotify 직접 검색)로 넘어갈 것으로 예상, 확인 필요
- [ ] 장르·결 체감: 30℃ 맑음은 차트 K-pop·J-pop에 몰리는 경향(사전 2차에서 다룸). 디깅은 사전 밖 장르 시드(예: Blinding Lights)에서 곡이 적게 나옴(6곡)

## iOS 작업 (맥, 다음 단계)

1. **설정 화면에 음악 앱 선택**(SET-002): Spotify·Apple Music, 기본 Spotify, 기기에만 저장(UserDefaults 등). 로그인 없음. Spotify 계정 연동(SET-001)은 내보내기 전용으로 그대로.
2. 날씨 요청에 `app` 붙이기: `WeatherCurationRepositoryImpl.swift`.
3. 응답 `link` 쓰기: `WeatherCurationDTO.swift`에 `link` 추가, `Track.swift`·`FetchTrackDeepLinkUseCase.swift`가 `spotifyUrl` 대신 `link.url`을 열도록. 그 뒤 서버 응답에서 `spotifyUrl` 제거(WTR-005 갱신).
4. 디깅 BFF 전환(#7): `GET /api/v1/curation/similar?title=&artist=&app=`.
5. 정책 SET-002·WTR-005의 iOS 근거 코드 칸 채우기.

## 남은 백엔드 작업

- Apple Music 이미지: 수집 때 iTunes 곡 링크·아트워크를 카탈로그 본 테이블과 분리된 서비스 참조로 저장(WTR-011 2-3 "다음 단계", 정책 수정 먼저). 저장 링크가 us 스토어라 한국 계정 Apple Music에서 열리는지 확인 필요.
- 가수 사전 2차(나머지 10개 씬, 팝·K-pop 포함)와 사전 내용 검토. 보류된 related: Burial, Father John Misty, Portishead.
- Redis 통합 테스트(Testcontainers) 6개는 Windows에 Docker가 없어 건너뜀. 맥에서 `./gradlew :app:test`로 확인.
- GitHub #14·#7 갱신, PR, 백업 DB 정리(`~/.musicsearch/catalog-*.db` 5개).
