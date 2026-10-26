# 인수인계: 시뮬 확인에서 나온 두 문제 (2026-10-26)

브랜치 `feat/own-recommendation-engine`에서 서버를 띄우고 iOS 시뮬로 확인하다 나온 문제와 원인이다. 코드는 아직 고치지 않았다.

- 작업 순서: **① 이미지 누락(백엔드, 윈도우에서)** → **② 디깅 iOS 전환(#7, 맥에서)**
- 관련 정책: [REC-001](../../policies/REC/REC-001-recommendation-engine.md), [DIG-001](../../policies/DIG/DIG-001-seed-based-recursive-digging.md), [WTR-011](../../policies/WTR/WTR-011-spotify-metadata-enrichment.md)

## 확인 환경

- 카탈로그: 사용자가 준 `catalog.db`를 `~/.musicsearch/catalog.db`에 둠 (곡 68,935, 아티스트 896). git 밖 파일이라 윈도우에서는 같은 파일을 `%USERPROFILE%\.musicsearch\catalog.db`로 옮겨야 한다.
- Redis 꺼짐(맥에 Docker 없음). fail-open이라 응답은 나오고 `/actuator/health`만 `DOWN`.
- 맥에서는 셸에 Java가 안 잡혀 있어 `JAVA_HOME=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`로 `./gradlew :app:bootRun` 실행.

## 문제 1. 날씨·디깅 결과에 이미지가 없는 곡

### 원인

Spotify 호출이 실패한 것이 아니다. 로그에 Spotify 오류·시간 상한 초과가 없었고, 같은 질의(`track:"…" artist:"…"`)로 직접 검색해도 결과가 없었다. **카탈로그에 Spotify에 없는 곡이 섞여 있다.**

서울 흐림 기준 날씨 추천 20곡 중 7곡, `Bags / Clairo` 디깅 20곡 중 3곡이 이미지 없음.

| 곡 | 성격 |
|---|---|
| Jay Park — Fan meeting (Aug. 2010), Music & Dance | 팬미팅 DVD 부록 |
| FKA Twigs — Bonus Track for Japan | 곡명이 아닌 자리 표시 제목 |
| Clairo — Dream Boy, Carbon Copy (2015) | 정식 발매 전 초기 곡 |
| GoGo Penguin — Garden Dog Barbeceue | 제목 오타 |
| Seong-Jin Cho — Ballade Nr. 2 F-Dur Op. 38 | 독일어 클래식 표기 |
| Mitski — I Want You (Live At WNYU The Sound Between) | 라이브 녹음 |
| Alex G — Ready, Snail Mail — Feeling Better (2015) | 초기 자체 발매 |

참고: 질의를 느슨하게(`Dream Boy Clairo`) 바꾸면 다른 곡("Hello?")이 걸린다. 엉뚱한 앨범 아트가 붙는 쪽이 더 나쁘다.

### 고칠 방향 (추천: 1 + 2)

1. **가져오기 필터 강화** — "Bonus Track", "(Live", "Fan meeting", 인터뷰·메이킹 같은 제목을 가져오기에서 제외. 지금 있는 "곡이 아닌 제목 제외"(커밋 `493a9a8`) 규칙을 넓힌다. 적용 뒤 `catalog.db` 재적재 필요.
2. **Spotify 미일치 곡을 추천에서 빼거나 순위 낮춤** — 보강 뒤 이미지 없는 곡을 거르고 다음 후보로 채운다.
   - 결정 필요: REC-001은 Spotify 메타데이터를 카탈로그에 저장하지 않는다. "Spotify에 없음" 표시를 카탈로그에 남기는 것이 이 금지에 걸리는지, 아니면 응답 시점에만 거를지 사용자에게 확인한다.
   - 응답 시점에만 거르면 20곡보다 적게 나갈 수 있다. 후보를 넉넉히 뽑아 보강한 뒤 20곡을 채우는 방식을 검토한다(WTR-011 보강 시간 상한 안에서).
3. (비추천) 검색 완화 재시도 — 오일치 위험.

어느 쪽이든 정책 변경이 먼저다. `policy-manager` 절차로 REC-001을 고친 뒤 코드를 바꾼다.

### 확인 방법

```bash
curl -s "localhost:8080/api/v1/curation/weather?lat=37.56&lon=126.97"
curl -s -G "localhost:8080/api/v1/curation/similar" --data-urlencode "title=Bags" --data-urlencode "artist=Clairo"
```

응답의 `tracks[].imageUrl`이 `null`인 곡 수를 센다.

## 문제 2. 디깅 화면이 결과를 못 불러옴

### 원인

iOS가 아직 백엔드가 아니라 **Last.fm `track.getsimilar`를 직접 호출**한다. 서버 로그에 `/similar` 요청이 한 번도 없었다.

- 호출 위치: `MusicSearch/Features/TrackSearch/Shared/Data/Sources/TrackRepositoryImpl.swift`의 `fetchSimilarTracks` → `LastFMAPI.fetchSimilarTracks`
- 사용처: `MusicSearch/Features/MusicDigging/Shared/Domain/Sources/FetchSimilarTracksUseCaseImpl.swift`
- Last.fm 직접 호출 결과: Radiohead — Creep 50곡, The Weeknd — Blinding Lights 0곡, IU — Love wins all 0곡, Clairo — Bags 0곡. 빈 목록이 많다.
- 백엔드 `GET /api/v1/curation/similar?title=Bags&artist=Clairo`는 20곡 정상.

DIG-001은 이미 유사곡 출처를 백엔드 `/similar`로 정했고 iOS 전환만 #7로 남아 있다.

### 고칠 방향

iOS 디깅을 백엔드 `/api/v1/curation/similar`로 전환(#7). 날씨 추천의 `WeatherAPI`(`/api/v1/curation/weather`, `BFF_BASE_URL`)와 같은 방식으로 호출한다. 백엔드가 Spotify 보강까지 해서 주므로 iOS의 `EnrichTracksUseCase` 단계가 필요한지도 함께 본다. 오류 코드는 COM-008, 화면 문구는 DIG-002를 따른다.
