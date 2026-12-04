# [WTR-011] 곡 이미지·링크 보강 규칙 (고른 음악 앱 기준)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | BFF 보강 (포트 `TrackMetadataEnricher`, 어댑터 `SpotifyMetadataEnricher`, 링크 `TrackLinks`) | `MusicSearch-Back` (`:domain`, `:infrastructure`) | 2026-12-03 |

---

## 1. 정책 개요
추천된 곡에 사용자가 고른 음악 앱([SET-002](../SET/SET-002-music-app-selection.md)) 기준으로 **이미지와 곡 링크**를 붙이는 규칙입니다.

**곡 선택은 이미지 출처에 의존하지 않습니다.** 이미지는 "있으면 붙이는 값"이고, 이미지 출처를 끄거나 바꾸거나 출처가 장애여도 응답 곡은 그대로입니다. 이미지 출처의 약관·제공 방식은 언제든 바뀔 수 있어서입니다 ([ADR-0013](../../adr/ADR-0013-music-app-links-and-optional-artwork.md)).

---

## 2. 상세 규칙 및 기준

### 2-1. 공통
| 항목 | 규칙 |
| :--- | :--- |
| **대상** | 추천 결과 **20곡**(후보를 더 뽑지 않는다). 보강 결과와 무관하게 **20곡 그대로 같은 순서로 응답** |
| **이미지 출처 구조** | 앱마다 보강 어댑터 하나. 어댑터가 없거나 설정으로 꺼져 있으면 모든 곡을 이미지 없이 응답 |
| **이미지를 못 찾은 곡** | **빼지 않는다.** 이미지 필드는 `null`, 앱은 기본 플레이스홀더를 보여 준다 |
| **곡 링크** | 어댑터가 곡을 찾았으면 그 앱의 **곡 링크**(`kind: track`). 못 찾았거나 어댑터가 없으면 서버가 문자열로 만든 **검색 링크**(`kind: search`). 검색 링크는 외부 호출이 없어 **항상 붙는다** |
| **검색 링크** | Spotify `https://open.spotify.com/search/{제목 가수}`, Apple Music `https://music.apple.com/search?term={제목 가수}` (UTF-8 퍼센트 인코딩, 공백은 `%20`) |
| **저장** | 보강 결과는 응답·응답 캐시([WTR-006](./WTR-006-cache-policy-and-no-auto-refresh.md))에만 쓰고 카탈로그에 저장하지 않는다. "못 찾음"도 저장하지 않는다 |

### 2-2. Spotify 어댑터 (`app=spotify`)
| 항목 | 규칙 |
| :--- | :--- |
| **동시성·시간** | 최대 8개 병렬, 보강 단계 전체 **3초**. 시간 안에 끝나지 않은 곡은 못 찾은 곡으로 본다 |
| **검색 쿼리** | `track:"제목" artist:"가수"` (제목·가수의 큰따옴표 제거), `type=track`, `limit=1` |
| **재검색** | 결과가 **0건일 때만**, 제목 끝의 괄호 묶음(`(...)`, `[...]`, 여러 개면 모두)과 끝의 ` - 부제`를 떼고 **1회** 다시 검색한다. 뗀 결과가 원래 제목과 같거나 비면 재검색하지 않는다. 3초 상한 안에서만 |
| **채택** | 검색 결과의 **첫 곡을 채택**한다. 가수명은 비교하지 않는다(검색어의 `artist:` 조건이 가수를 거른다) |
| **채우는 필드** | `imageUrl`(앨범 이미지 첫 번째 = 가장 큼), `thumbnailUrl`(마지막 = 가장 작음), `albumTitle`, `albumType`, `releaseDate`(Spotify 문자열 그대로), 곡 링크(`external_urls.spotify`) |
| **유지하는 필드** | `id`, `mbid`, `title`, `artist`는 원본([WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md)) 유지 |
| **전부 실패** | 한 곡도 찾지 못하면(Spotify 장애로 보고) 응답 캐시 TTL을 **5분**으로 줄인다([WTR-006](./WTR-006-cache-policy-and-no-auto-refresh.md)). 곡은 그대로 20곡 |

### 2-3. Apple Music (`app=apple-music`)
| 항목 | 규칙 |
| :--- | :--- |
| **현재** | 이미지 어댑터 없음. 이미지 `null`, 링크는 검색 링크 |
| **다음 단계 (구현 전)** | 카탈로그 수집([REC-001](../REC/REC-001-recommendation-engine.md) 3절) 때 iTunes 곡 링크·아트워크를 카탈로그 본 테이블과 **분리된 서비스 참조**로 저장하고, 응답할 때 외부 호출 없이 붙인다. Apple 조건상 iTunes 아트워크는 Apple Music으로 연결하는 곡에만 쓴다. 이 단계는 정책을 다시 고친 뒤 구현한다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 대부분의 곡에 이미지가 붙고, 못 찾은 곡은 플레이스홀더로 보입니다. 이미지가 없어도 곡 수는 줄지 않습니다.
- 곡을 탭하면 고른 앱의 곡 화면이, 곡을 못 찾았으면 고른 앱의 검색 화면이 열립니다.
- 외부 API가 느려도 보강 단계는 3초를 넘기지 않습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 검색 경로의 Last.fm `track.getInfo` 폴백([SRC-006](../SRC/SRC-006-metadata-enrichment-concurrency.md))은 날씨 경로에 적용하지 않습니다.
- **연관 정책 / 안건**:
- [SET-002: 곡을 열 음악 앱 선택](../SET/SET-002-music-app-selection.md)
- [WTR-005: BFF 단일 엔드포인트 수신](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [WTR-010: Last.fm 수신 곡 정제 및 식별자 규칙](./WTR-010-lastfm-track-normalization-and-identity.md)
- [COM-006: 외부 API 호출 타임아웃 및 재시도 표준](../COM/COM-006-external-api-timeout-and-retry.md)
- [COM-007: 서버 Spotify 앱 토큰 관리](../COM/COM-007-server-spotify-token-management.md)
- [WTR-006: 서버 Redis 캐시 및 GPS 격자화](./WTR-006-cache-policy-and-no-auto-refresh.md)
- [ADR-0013: 고른 음악 앱 기준 링크와 교체 가능한 이미지 출처](../../adr/ADR-0013-music-app-links-and-optional-artwork.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF 공통: `domain/src/main/kotlin/com/musicsearch/back/domain/track/TrackMetadataEnricher.kt` (예외 없이 같은 순서로 반환하는 포트, 앱별 어댑터), `domain/.../track/TrackLink.kt` (`TrackLinks` 검색 링크), `domain/.../curation/TrackEnrichment.kt` (앱별 어댑터 선택, 빼지 않고 링크 채우기, 다른 앱 링크 교체, 전부 실패 판정)
- Spotify 어댑터: `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/spotify/SpotifyMetadataEnricher.kt` (쿼리, 0건일 때 제목 꼬리를 뗀 재검색(`withoutTail`), 첫 결과 채택, 필드 매핑, 8개 병렬, 3초 상한)
- 규칙의 출처 (iOS): `MusicSearch/Features/TrackSearch/Shared/Domain/Sources/EnrichTracksUseCaseImpl.swift (쿼리 형식, 큰따옴표 제거)`, `MusicSearch/Core/Infrastructure/Spotify/DTOs/SpotifyDTOs.swift (SpotifyTrackDTO.toDomain: 이미지 첫 번째/마지막)`

### 주요 값 및 원문 표현식
- `대상 20곡, 쿼리 track:"제목" artist:"가수", limit 1, 0건이면 제목 꼬리 떼고 1회 재검색, 병렬 8, 보강 단계 상한 3초, 전부 실패 시 캐시 5분`
- `설정 spotify.enrichment-enabled (기본 true). false면 Spotify 이미지 없이 검색 링크만`

### 검증 방법
- `infrastructure SpotifyMetadataEnricherTests: 쿼리 형식과 큰따옴표 제거, 제목의 & 인코딩, 한글·일본어 가수명과 영문 결과·여러 가수도 첫 결과 채택, 0건일 때만 꼬리 뗀 재검색, 필드 매핑(곡 링크 포함), 결과 없음·5xx·토큰 실패 시 원본 유지와 순서 보존, 상한 초과 곡만 원본 유지, 동시 호출 최대 8개`
- `domain TrackEnrichmentTests, MusicAppTests: 못 찾은 곡도 같은 순서로 남고 검색 링크가 붙음, 다른 앱 링크는 교체, 어댑터 없는 앱·빈 목록은 전부 실패가 아님, 검색 링크 인코딩`
- `2026-10-27 실서버 측정(app별): 날씨 spotify 20곡 중 이미지 17·곡 링크 17·검색 링크 3, apple-music 20곡 모두 검색 링크(0.1초), 디깅 spotify 20곡 중 이미지 17, 모르는 app은 400`
- `2026-10-27 가수명 비교 폐기 후 실측: 날씨 서울·부산·제주와 디깅 밤편지·Blinding Lights·Hype Boy 120곡 중 이미지 없음 8곡(전: 서울 5/20, 부산 10/20, Blinding Lights 13/20, Hype Boy 13/20). 남은 8곡은 사전 밖 한글 가수명(뉴진스, 튜이드 등)과 Spotify에 없는 곡. 표본에서 잘못 붙은 이미지는 보지 못함`

### 비고
- `2026-10-17 실측: 20곡 중 4곡이 보강되지 않음. Last.fm은 참여 가수를 가수명 한 줄에 붙이고 Spotify는 가수 목록을 따로 주어 불일치했으므로 feat. 이후를 제거하고 비교하도록 함`
- `가수 별칭 차이(예: Musiq / Musiq Soulchild)는 허용하지 않음. 원본으로 시작하면 허용하는 방식은 다른 가수의 곡에 이미지가 붙는 오탐(Mac / Mac Miller 등)이 생기므로 제외. &나 쉼표로 가수를 쪼개 비교하는 방식도 한 팀의 이름(Simon & Garfunkel)을 깨뜨리므로 보류`
- `2026-10-27 가수명 비교 폐기: 카탈로그의 한글·일본어 가수명(아일릿, 藤井 風)과 Spotify 영문명(ILLIT, Fujii Kaze)이 달라 이미지 없는 곡 39곡 중 28곡이 맞는 결과를 버린 것이었음. 비교는 잘못 붙은 사례 없이 예방으로 넣은 것이라 백엔드 이전 iOS 방식(첫 결과 채택)으로 되돌림. 잘못된 이미지가 실제로 확인되면 그 사례를 테스트로 남기고 다시 정한다`
- `아래 2026-10-17·18의 주 가수명·별칭(Musiq)·Mac/Mac Miller 비고는 폐기된 가수명 비교의 이력`
- `2026-10-26의 "못 찾은 곡은 응답에서 제외"는 이미지 출처가 응답 곡을 좌우하게 만들어 2026-10-27 폐기. 후보도 30곡 → 20곡으로 줄어 요청당 Spotify 호출이 줄었다`
- `병렬은 JDK 21 가상 스레드 + 세마포어(8)로, 전체 상한은 invokeAll 타임아웃으로 구현. 검색어는 URI 템플릿 변수로 넘겨 &, + 같은 문자도 인코딩됨`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-17 BFF 외부 API 연동(Phase 3-4) 정책 보강으로 신설`
- `2026-10-17 BFF 구현 반영 (포트·어댑터 근거 코드와 검증 테스트 기입)`
- `2026-10-17 보강 0곡 결과는 캐시 TTL 5분(WTR-006) 연결`
- `2026-10-17 채우는 필드에 spotifyUrl 추가`
- `2026-10-17 BFF 구현 반영 (spotifyUrl 매핑, 보강 실패 시 원본의 값 유지)`
- `2026-10-18 가수 매칭을 주 가수명(feat., ft., featuring 이후 제거) 기준으로 개선`
- `2026-10-26 후보 30곡 보강, 찾지 못한 곡은 응답에서 제외(응답 시점만 판단), 전부 실패 시 원본 20곡·5분 캐시, Last.fm 이미지 문구 정리 (시뮬 확인 후속)`
- `2026-10-27 고른 음악 앱 기준으로 개정: 이미지는 선택 사항(못 찾은 곡도 빼지 않음, 대상 20곡), 곡 링크와 검색 링크, 앱별 어댑터와 끄기 설정, Apple Music은 다음 단계 (SET-002, ADR-0013)`
- `2026-10-27 가수명 비교 폐기(첫 결과 채택), 0건일 때 제목 꼬리 떼고 1회 재검색 (이미지 누락 39곡 분석)`
</details>
