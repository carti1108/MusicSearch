# 인수인계: 추천 곡 이미지 누락 (백엔드, 2026-10-27)

브랜치 `feat/own-recommendation-engine`. `git pull --rebase`로 시작한다. **iOS는 고칠 것이 없다.** 앱은 서버가 준 `imageUrl`·`link`를 그대로 쓰고, 이미지가 `null`이면 기본 이미지를 보여 준다.

- 관련 정책: [WTR-011](../../policies/WTR/WTR-011-spotify-metadata-enrichment.md) (2-2 Spotify 어댑터, 2-3 Apple Music), [REC-001](../../policies/REC/REC-001-recommendation-engine.md), [SET-002](../../policies/SET/SET-002-music-app-selection.md)
- 정책을 먼저 고치고(`policy-manager` 절차) 코드를 바꾼다.

## 이번에 끝난 것 (맥 세션)

인수인계 [2026-10-27-mac-simulator-handoff.md](./2026-10-27-mac-simulator-handoff.md)의 iOS 작업 1~5 완료.

- 설정 화면 "곡을 열 음악 앱"(Spotify·Apple Music, 기기 저장, 기본 Spotify)
- 날씨·디깅 요청에 `app`, 응답 `link`로 곡 열기(`link` → 앱 검색 순서)
- 디깅을 BFF `/api/v1/curation/similar`로 전환(#7), iOS의 Last.fm `track.getsimilar` 삭제
- 서버 응답과 iOS `Track`에서 `spotifyUrl` 삭제 (WTR-005)
- 정책 SET-002·WTR-005·DIG-001·CHT-010, OQ-COM-001 갱신

## 문제 1. Spotify 모드에서 이미지 없는 곡

### 측정 (2026-10-27, 카탈로그 7,005곡)

날씨 3곳(서울·부산·제주)과 디깅 3곡(밤편지·Blinding Lights·Hype Boy) 응답에서 이미지 없는 곡 39개를 모아 같은 쿼리로 Spotify를 직접 검색했다.

| 원인 | 곡 수 | 예 (카탈로그 → Spotify) |
|---|---|---|
| **검색은 맞게 됐는데 매칭 검증에서 버림** | 28 | `아일릿` → ILLIT, `藤井 風` → Fujii Kaze, `あいみょん` → Aimyon, `백예린` → Yerin Baek, `검정치마` → The Black Skirts, `Post Malone & Swae Lee` → [Post Malone, Swae Lee], `Broccoli you too` → `Broccoli, you too?` |
| 제목 꼬리 때문에 검색 실패 | 7 | `Fast Car (Mixed)`, `슬픈 우연 (2012 Remastered)`, `Trip (feat. Hannah)`, `Day By Day (베를린 테라스 라이브 Version)`, `Life At a Top People's Health Farm (Remastered)` |
| 못 찾음 | 4 | 뉴진스 `OMG`·`Bubble Gum`, 코르티스 `REDRED`, Yerin Baek `His ocean` |

핵심: 카탈로그는 가수명을 한글·일본어로 저장하고 Spotify는 영문명을 돌려준다. WTR-011 2-2 매칭 검증은 "결과 가수 중 하나가 원본 주 가수명과 (소문자·공백 정리 후) 같을 때만 채택"이라 맞는 곡을 버린다. Spotify 검색 자체는 `artist:"아일릿"`으로도 ILLIT을 찾는다.

카탈로그에 ISRC가 없다(`tracks.isrc` 0건, iTunes Search API가 주지 않음). ISRC 검색은 쓸 수 없다.

### 고칠 방향 (WTR-011 2-2 수정)

1. **가수명 비교 넓히기** — 원본 가수 표기를 `&`·`,`로도 나눠 하나라도 맞으면 채택. 가수 사전(`seed-artists.json`)의 `aliases`를 같은 가수로 인정. 비교 전에 문장부호(쉼표·물음표·마침표) 제거.
2. **문자 체계가 다를 때** — 원본 가수명이 비라틴(한글·가나·한자)이고 결과 가수명이 라틴이면, 정규화한 제목이 같을 때 채택. 쿼리에 `artist:"원본"`이 이미 들어가 있어 오탐 위험이 낮다. 오탐 사례가 나오면 이 규칙만 끈다.
3. **검색 실패 곡만 1회 재검색** — 제목 끝 괄호(`(Remastered)`, `(feat. …)`, `(… Version)`, `(Mixed)`)와 ` - 부제`를 떼고 다시 검색. 보강 상한 3초 안에서.
4. **데이터** — 사전 밖 가수(뉴진스 → NewJeans, 코르티스 → CORTIS 등)는 별칭 추가. 사전 2차 작업과 같이 해도 된다.

표본 기준 예상: 1~3으로 39곡 중 35곡 복구.

- 코드: `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/spotify/SpotifyMetadataEnricher.kt` (`enrichOne`의 쿼리, `artistMatches`, `primaryArtist`)
- 별칭을 쓰려면 가수 사전을 어댑터에 넘기는 길이 필요하다(현재 Spotify 어댑터는 사전을 모른다). 포트로 주입할지 정한다.
- 테스트: `SpotifyMetadataEnricherTests`에 위 표의 사례를 그대로 넣는다(한글·일본어 가수, `&` 여러 가수, 문장부호, 제목 꼬리, 오탐이 되면 안 되는 다른 곡).

## 문제 2. Apple Music 모드에서 이미지 전부 없음

버그가 아니다. WTR-011 2-3 "현재: 이미지 어댑터 없음. 이미지 `null`, 링크는 검색 링크" 그대로다.

다음 단계(정책에 적힌 방향): 카탈로그 수집(iTunes) 때 곡 링크·아트워크를 카탈로그 본 테이블과 분리된 서비스 참조로 저장하고, 응답할 때 외부 호출 없이 붙인다. iTunes 아트워크는 Apple Music으로 연결하는 곡에만 쓴다.

- 정책 WTR-011 2-3 수정이 먼저다.
- 수집 코드: `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/apple/ITunesArtistTrackSource.kt`. iTunes Search 응답의 `trackViewUrl`·`artworkUrl100`을 지금은 버린다.
- 저장 링크가 us 스토어라 한국 계정 Apple Music에서 열리는지 확인 필요.
- 적용 뒤 카탈로그를 다시 수집해야 한다(약 18분, 수집 중 Gradle 빌드·테스트 금지).

## 확인 방법

```bash
curl -s "localhost:8080/api/v1/curation/weather?lat=37.5665&lon=126.978"
curl -s -G "localhost:8080/api/v1/curation/similar" --data-urlencode "title=Hype Boy" --data-urlencode "artist=NewJeans"
curl -s "localhost:8080/api/v1/curation/weather?lat=37.5665&lon=126.978&app=apple-music"
```

`tracks[].imageUrl`이 `null`인 곡 수를 센다. 이번 측정값: 서울 날씨 5/20, 부산 10/20, 디깅 Blinding Lights 13/20, Hype Boy 13/20.

## 그 밖에

- 백엔드 전체 테스트(맥, 2026-10-27): 308개 중 실패 0, 건너뜀 6(Redis Testcontainers, 맥에도 Docker 없음).
- 맥에서는 OpenWeatherMap 연결이 2초를 넘겨 첫 날씨 요청이 `WEATHER_UNAVAILABLE`로 실패할 때가 있었다(연결 상한 2초, 다시 요청하면 성공). 코드 문제는 아님.
