# 시뮬 확인 후속 리팩터링 계획: 이미지 누락 + 디깅 iOS 전환 (#14, #7)

> 근거: `2026-10-26-simulator-check-findings-handoff.md` (커밋 `6179793`).
> 순서: **Part A 백엔드(Windows)** → **Part B iOS 디깅 전환(맥)**. 각 Part는 정책을 먼저 고친 뒤 코드를 바꾼다(AGENTS.md §2).
> iOS 빌드·테스트는 사용자가 실행한다. 백엔드 테스트는 Claude가 실행한다.

## 결정이 필요한 것 (계획 승인 때 함께 정한다)

| # | 질문 | 추천 | 이유 |
|---|---|---|---|
| D1 | Spotify에서 못 찾은 곡을 어디서 거를까 | **응답 시점에만** 거른다. 카탈로그에 "Spotify에 없음"을 저장하지 않는다 | REC-001은 Spotify 메타데이터를 카탈로그에 저장하지 않는다. "없음" 표시도 Spotify 결과에서 나온 정보라 경계가 애매하다. 응답 시점 거르기는 이 문제를 피한다 |
| D2 | 걸러서 모자란 곡을 어떻게 채울까 | 후보를 **30곡(1.5배)** 뽑아 보강한 뒤 보강된 곡에서 20곡 | 시뮬에서 20곡 중 최대 7곡(35%)이 미일치. 30곡이면 대부분 20곡을 채운다. 보강 3초 상한(WTR-011) 안에서 동시 8개로 약 4회분 |
| D3 | Spotify 장애로 한 곡도 보강하지 못하면 | **원본 그대로 20곡**을 내보내고 5분만 캐시(지금 규칙 유지) | 장애 때 0곡 실패로 만들지 않는다. "보강된 곡만"은 Spotify가 정상일 때의 규칙이다 |
| D4 | 가져오기에서 더 거를 제목 | **Spotify에 있을 리 없는 것만**(영상 부록, 곡명 대신 들어간 자리 표시 제목). 라이브·데모·리믹스는 거르지 않는다 | 라이브·데모도 Spotify에 있는 경우가 많다. 제목으로 추측해 버리지 않고, 실제 미일치는 A2가 Spotify 결과로 판단한다 |
| D4-2 | 같은 곡을 합칠 때 표시 제목 | **가장 깔끔한 제목**(괄호·` - ` 꼬리가 없는 것, 같으면 더 많은 발매에 실린 것) | 시뮬의 `I Want You (Live At WNYU …)`는 스튜디오판과 이미 한 곡으로 합쳐졌는데 먼저 읽힌 라이브 제목이 남아 Spotify 검색이 실패했다 |
| D5 | 이미 적재한 카탈로그 처리 | **재적재**(약 1시간, 백업 후 빈 DB에서) | 제목 고르기(D4-2)는 가져올 때 일어나는 일이라 SQL로 고치기 어렵다 |

---

## Part A: 이미지 누락 (백엔드, Windows)

### A0. 정책 개정 (`policy-manager`)
- **REC-001 선택 기준**: 제외 제목에 A1 목록(영상 부록, 자리 표시 제목)을 더한다. **같은 곡 판정**에 "표시 제목은 가장 깔끔한 제목"(A1-2)을 더한다.
- **WTR-011**(Spotify 보강) / **WTR-005**(날씨 응답) / **DIG-001**(디깅): "보강에 실패한 곡은 원본 유지" → "Spotify에서 찾은 곡만 응답한다. 후보를 30곡 뽑아 보강하고 보강된 곡 중 20곡. 한 곡도 보강하지 못하면(Spotify 장애) 원본 20곡을 그대로 응답하고 5분 캐시". 응답 곡 수는 지금처럼 1~20곡.
- CHANGELOG, 각 이력.

### A1. 가져오기 제목 규칙 확장 — Spotify에 있을 리 없는 것만 (`:domain`)
- **Modify**: `domain/.../catalog/TrackTitleRules.kt`, `TrackTitleRulesTests.kt`
- 추가로 거르는 제목 (대소문자 무시):
  - 영상·부록: `fan meeting`, `interview`, `making of`, `behind the scenes`, `commentary`가 들어간 제목
  - 자리 표시: 곡명 대신 `bonus track`이 들어간 제목 (`Bonus Track for Japan`, `Japanese Bonus Track`)
- **거르지 않는다**: 라이브(`(Live At …)`), 데모, 리믹스, 리마스터. Spotify에 있는 경우가 많고, 실제 미일치는 A2가 처리한다.
- 남아야 하는 곡(테스트로 고정): `Live Forever`, `Creep (Live)`, `Demo`, `The Making Of Love`처럼 단어만 겹치는 곡명은 경계를 보고 판단한다.
- **Verify**: `./gradlew :domain:test --tests '*TrackTitleRules*' --tests '*ImportCatalog*'`

### A1-2. 같은 곡을 합칠 때 가장 깔끔한 제목을 남기기 (`:domain`)
- **Modify**: `domain/.../catalog/ImportCatalogUseCase.kt` — 같은 정규화 키의 제목 후보를 모아 하나를 고른다.
  - 1순위: 괄호(`(…)`, `[…]`)나 ` - ` 꼬리가 없는 제목
  - 2순위: 더 많은 발매에 실린 제목
  - 3순위: 더 짧은 제목
- 이미 있는 곡(이전 가져오기)도 새 후보와 함께 다시 고른다.
- **Test**: `ImportCatalogUseCaseTests`에 "라이브 발매가 먼저 와도 스튜디오 제목이 남는다", "꼬리 없는 제목이 없으면 가장 많이 실린 제목", "라이브로만 있으면 라이브 제목 유지".

### A2. 응답 시점 Spotify 미일치 거르기 (`:domain`)
- **Create**: `domain/.../curation/EnrichedPick.kt` — 추천 후보 → 보강 → 고르기를 한 곳에 둔다(날씨·디깅 공용).
  - `fun pickEnriched(candidates: List<Track>, enriched: List<Track>, limit: Int): Picked`
  - 보강된 곡(원본과 달라진 곡)이 하나라도 있으면 보강된 곡만 순서대로 `limit`개.
  - 하나도 없으면(Spotify 장애) 원본 앞 `limit`개, `degraded = true` → TTL 5분(`CurationTtl`).
- **Modify**: `CurateMusicForWeatherUseCase`, `FindSimilarTracksUseCase` — `recommend(…, TRACK_LIMIT)` → `recommend(…, CANDIDATE_LIMIT = 30)` 후 `pickEnriched`. `CurationTtl.of`는 `Picked.degraded`를 쓰도록 단순화.
- 엔진의 다양성 규칙(아티스트당 2곡)은 후보 30곡에도 그대로 걸린다.
- **Test**: `EnrichedPickTests`(일부 미일치 → 보강된 곡만, 전부 미일치 → 원본 20곡·degraded, 보강된 곡이 20곡보다 적으면 있는 만큼), 기존 `CurateMusicForWeatherUseCaseTests`·`FindSimilarTracksUseCaseTests`에 "후보 30곡 요청", "미일치 곡은 응답에서 빠짐" 추가.
- **Verify**: `./gradlew :domain:test`

### A3. Spotify 보강 시간 확인 (`:infrastructure`, 코드 변경 없을 수도 있음)
- 30곡 × 동시 8개가 3초 상한(WTR-011) 안에 끝나는지 실제 호출로 잰다. 넘으면 상한을 유지하고 시간 안에 끝난 곡만 보강된 곡으로 본다(지금 동작).

### A4. 카탈로그 재적재 (D5)
- `~/.musicsearch/catalog.db` 백업 → 빈 DB로 Discogs 덤프 전체 가져오기(약 1시간, 백그라운드) → 곡 수·제목 꼬리 비율 보고.
- 맥에서도 같은 DB를 쓰므로 새 파일을 다시 맥으로 옮긴다(git 밖).

### A5. 확인
- `./gradlew test` 한 번(Docker 켜고).
- 서버를 띄워 시뮬 확인 때와 같은 질의로 `imageUrl == null` 곡 수를 센다. 기대: Spotify 정상이면 0.
  ```bash
  curl -s "localhost:8080/api/v1/curation/weather?lat=37.56&lon=126.97"
  curl -s -G "localhost:8080/api/v1/curation/similar" --data-urlencode "title=Bags" --data-urlencode "artist=Clairo"
  ```
- 커밋: `fix: Spotify에서 못 찾은 곡을 응답에서 빼고 후보로 채움 (WTR-011, REC-001)`, `feat: 같은 곡의 표시 제목은 가장 깔끔한 제목으로, 영상 부록·자리 표시 제목 제외 (REC-001)`

---

## Part B: 디깅 iOS 전환 (#7, 맥)

### B0. 정책 확인·개정
- DIG-001: 출처는 이미 백엔드 `/api/v1/curation/similar`. 전환 뒤 "iOS 전환은 #7" 비고 삭제.
- DIG-002: 실패 알럿 문구 그대로. COM-008 코드 → 알럿 매핑만 확인(`INVALID_REQUEST`, `TRACKS_UNAVAILABLE`, 네트워크 오류 모두 같은 실패 알럿).
- 열린 안건 OQ-COM-001(앱의 Last.fm·Spotify 자격증명): 디깅 경로가 빠진 뒤 남은 사용처(검색·차트)를 다시 적는다.

### B1. 디깅 API 클라이언트 (`MusicDigging/Shared/Data`)
- **Create**: `SimilarTracksAPI.swift`(`GET /api/v1/curation/similar?title=&artist=`, `BFF_BASE_URL` — `WeatherAPI`와 같은 방식), `SimilarTracksDTO.swift`, `SimilarTracksRepositoryImpl.swift`
- 곡 DTO는 날씨 응답과 같은 모양(WTR-005 스키마)이라 `WeatherCurationDTO`의 곡 DTO를 공용 위치로 옮겨 함께 쓴다. 옮길 모듈은 Tuist 5계층 규칙에 맞춰 정한다(예: Core의 BFF 공용 모듈).
- 오류: 서버 에러 본문(`code`)을 해석해 도메인 에러로 바꾼다(`WeatherCurationRepositoryImpl`의 방식 재사용).

### B2. 유스케이스 교체 (`MusicDigging/Shared/Domain`)
- **Modify**: `FetchSimilarTracksUseCaseImpl` — `trackRepository.fetchSimilarTracks` + `enrichTracksUseCase` → 새 저장소 한 번 호출. 백엔드가 Spotify 보강까지 하므로 iOS 보강 단계는 뺀다.
- **Modify**: 조립 `AppComponent.swift`, `MusicDiggingBuilder.swift`, Example 앱 컴포넌트.

### B3. Last.fm 유사곡 경로 삭제
- `TrackRepository.fetchSimilarTracks`, `TrackRepositoryImpl.fetchSimilarTracks`, `LastFMAPI.fetchSimilarTracks`, `TrackSimilarResponseDTO`가 다른 곳에서 쓰이지 않으면 삭제. 검색·차트의 Last.fm 호출은 이번 범위 밖.

### B4. 테스트 (Swift Testing, Given-When-Then)
- `SimilarTracksRepositoryImpl`: 성공 응답 디코딩(null 필드 포함), `TRACKS_UNAVAILABLE`·`INVALID_REQUEST` 본문을 도메인 에러로, 쿼리 인코딩(곡명에 `&`·공백).
- `FetchSimilarTracksUseCaseImpl`: 저장소 결과를 그대로 돌려주고 보강을 부르지 않음.
- `MusicDiggingInteractor` 기존 테스트 유지(시드 교체, 이전 작업 취소).
- **사용자 실행**: `tuist generate` → `tuist test MusicDigging`(스킴 이름은 생성 결과에 맞춤). 결과를 붙여 주면 다음 단계로.

### B5. 시뮬 확인
- 디깅: Radiohead — Creep, The Weeknd — Blinding Lights, IU — Love wins all, Clairo — Bags가 모두 결과를 보여야 한다(이전 Last.fm 직접 호출은 3건 0곡).
- 서버 로그에 `/similar` 요청이 찍히는지 본다.
- 커밋: `feat: 디깅을 백엔드 유사곡 API로 전환 (#7, DIG-001)`, `refactor: Last.fm 유사곡 호출 삭제`

---

## 마무리
- 브랜치 전체 리뷰(sonnet), AI 활용 기록(`Back/ai-docs/ai-usage/log/`), 인수인계 메모 갱신.
- GitHub: #14 본문 갱신, #7 종료 코멘트, PR — 사용자 확인 뒤.
