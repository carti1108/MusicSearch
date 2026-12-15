# [ADR-0018] 클라이언트 곡·앨범 검색을 iTunes Search API로 전환하고 Last.fm 제거

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `대체됨 (→ ADR-0025)` | 2026-12-04 | `MusicSearch` (iOS), `Shared/Data` | [ARC-010](../policies/ARC/ARC-010-search-debounce-and-query-limits.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md), [COM-009](../policies/COM/COM-009-global-audio-preview.md) |

---

## 1. 배경
- iOS의 외부 곡 검색(검색 탭, 기록 추가 시 검색)은 Spotify Search를 먼저 부르고, 에러이거나 결과가 0건이면 Last.fm으로 넘어간다([SRC-005](../policies/SRC/SRC-005-search-source-fallback.md)). Spotify 검색에는 앱에 남은 Spotify 자격증명이 쓰인다.
- 백엔드는 [ADR-0010](./ADR-0010-in-backend-metadata-recommendation-engine.md)에서 Last.fm을 뺐지만, iOS 앱은 세 곳에서 Last.fm을 쓴다.
  - `track.search`: 위 외부 검색의 폴백
  - `track.getInfo`: Spotify 보강이 실패했을 때의 폴백
  - `tag.gettoptracks`: 의존성으로 연결만 되어 있고 실행하는 화면이 없다
- Last.fm은 2026-12에 차트 메서드(`chart.gettoptracks`, `chart.gettopartists`)를 키 소유자의 Pro 구독 전용으로 바꿨다(error 33, HTTP 403). 그 결과 차트 탭이 경고 없이 비었다. 다른 메서드도 같은 방식으로 끊길 수 있다.
- Last.fm은 API 키가 필요하다. 이 키는 서버로 옮기지 못한 채 앱에 남아 있다([COM-005](../policies/COM/COM-005-external-api-credential-hiding.md)의 미이관 경로 예외).
- `track.search`는 곡만 돌려준다. [ARC-019](../policies/ARC/ARC-019-album-track-archive-and-anchor.md)의 곡·앨범 아카이브에는 앨범 검색이 필요하다.
- 30초 미리듣기([COM-009](../policies/COM/COM-009-global-audio-preview.md), [ADR-0004](./ADR-0004-global-audio-preview-and-itunes-search-api.md))는 iTunes를 쓰기로 했지만, 근거 코드로 적힌 `iTunesSearchAPIClient.swift`가 iOS 코드에 없다.
- 백엔드 카탈로그([ADR-0012](./ADR-0012-itunes-catalog-and-curated-music-dictionary.md))는 iTunes `trackId`·`collectionId`를 키로 쓴다. `POST /api/v1/genres/suggest`의 1단계가 이 카탈로그와 매칭한다.

## 2. 결정
- 클라이언트의 곡·앨범 검색을 iTunes Search API 단일 출처로 옮긴다. Spotify 1차 검색과 Last.fm 폴백을 모두 대체한다.
  - 곡: `search?entity=song`
  - 앨범: `search?entity=album`
  - 앨범 수록곡: `lookup?id={collectionId}&entity=song`
- 검색 결과의 이미지, 앨범명, 발매일, `previewUrl`(30초)을 그대로 쓴다. 미리듣기(COM-009)도 같은 응답으로 해결한다.
- 클라이언트가 iTunes를 직접 호출한다. 백엔드를 거치지 않는다.
- Last.fm 의존성을 모두 제거한다: `LastFMAPI`, `TrackRepository`의 Last.fm 경로, `FetchTracksByTagUseCase`, `LASTFM_API_KEY` 설정.
- Spotify 보강(`EnrichTracksUseCase`)은 이미지 보강용이 아니라 고른 음악 앱의 링크를 만드는 용도로만 남긴다([SET-002](../policies/SET/SET-002-music-app-selection.md)).
- 장르 태그는 Last.fm `track.getInfo` 대신 백엔드 장르 제안 API로 받는다([ARC-015](../policies/ARC/ARC-015-predefined-genres-metadata-scope.md)).

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **Last.fm 유지** | 지금 코드 그대로 | 키를 앱에 둬야 함. 메서드가 예고 없이 유료로 바뀐 전례가 있음. 앨범 검색과 미리듣기를 따로 붙여야 함 |
| **Spotify Search** | 메타데이터가 풍부함 | 토큰이 필요해 비밀 키를 숨기려면 백엔드 경유가 필수. 미리듣기 URL이 대부분 제공되지 않음 |
| **백엔드 경유 iTunes** (`GET /api/v1/search`) | 웹 버전에서 CORS를 피할 수 있음. 응답 형식을 서버가 통제 | iTunes는 IP마다 분당 약 20회로 제한함(`ITunesArtistTrackSource` 참고). 모든 사용자 요청이 서버 IP 하나에 몰림. [ADR-0016](./ADR-0016-carti-ribs-swift-multiplatform-stack-and-slim-backend.md)의 슬림한 백엔드 방향과도 어긋남 |
| **클라이언트 직접 iTunes (채택)** | 무료, 키 없음, 호출 제한이 사용자마다 따로 적용됨. 곡·앨범·미리듣기를 한 출처에서 해결. 카탈로그 키와 체계가 같음 | 스토어(국가)마다 결과가 다름. 메타데이터가 Spotify보다 적음 |

## 4. 트레이드오프
| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 앱에 남은 Last.fm 키와 외부 유료 전환 위험 제거. 앨범 검색 가능. 미리듣기를 추가 호출 없이 해결. 검색 결과의 iTunes ID가 장르 제안의 카탈로그 매칭과 바로 맞음 |
| **감수하는 것** | 결과가 스토어 국가(`country`)에 따라 다름(기본값은 ARC-010 수정 때 정함). Last.fm `mbid`를 더 받지 않음(지금 쓰는 기능 없음). 웹 버전(Phase 4)에서 iTunes가 CORS를 허용하는지 확인하지 않았음. 막히면 그때 백엔드 경유를 다시 검토 |
