# [WTR-011] Spotify 메타데이터 보강 규칙

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | BFF 메타데이터 보강 (포트 `TrackMetadataEnricher`, 어댑터 `SpotifyMetadataEnricher`) | `MusicSearch-Back` (`:domain`, `:infrastructure`) | 2026-10-26 |

---

## 1. 정책 개요
[WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md)으로 정제된 곡에 Spotify 검색으로 **앨범 아트, 앨범 정보, 발매일**을 채우는 규칙입니다. 보강이 실패해도 **전체 응답은 실패시키지 않습니다.**

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **대상과 동시성** | 추천 후보 **최대 30곡**(응답 20곡의 1.5배), 최대 8개 병렬 ([WTR-005](./WTR-005-track-fetch-and-metadata-enrichment.md)) |
| **검색 쿼리** | `track:"제목" artist:"가수"` (제목·가수의 큰따옴표 제거), `type=track`, `limit=1` |
| **매칭 검증** | 결과 곡의 가수 중 하나가 원본의 **주 가수명**과 같을 때만 채택. 주 가수명은 원본 가수 표기에서 **`feat.`, `ft.`, `featuring`(대소문자 무시, 앞뒤에 공백이 있을 때)과 그 뒤를 제거**한 값이며, 소문자 변환·앞뒤 공백 제거 후 비교. 제거 후 빈 문자열이면 불일치. 다르면 보강하지 않음 |
| **채우는 필드** | `imageUrl`(앨범 이미지 첫 번째 = 가장 큼), `thumbnailUrl`(마지막 = 가장 작음), `albumTitle`, `albumType`, `releaseDate`(Spotify 문자열 그대로: `yyyy`, `yyyy-MM`, `yyyy-MM-dd`), `spotifyUrl`(Spotify 곡 페이지 URL, 응답의 `external_urls.spotify`) |
| **유지하는 필드** | `id`, `mbid`, `title`, `artist`는 원본([WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md)) 유지 |
| **이미지** | Spotify 이미지만 쓴다. 카탈로그에는 이미지가 없다 |
| **시간 상한** | 보강 단계 전체 **3초**. 시간 안에 끝나지 않은 곡은 보강되지 않은 곡으로 본다 |
| **찾지 못한 곡** | 검색 0건, 가수 불일치, 타임아웃, 4xx/5xx, 토큰 실패로 보강되지 않은 곡은 **응답에서 뺀다**. 보강된 곡 중 앞에서부터 최대 20곡을 응답한다(20곡보다 적을 수 있음). 이 판단은 **응답할 때만** 하고, "Spotify에 없음"을 카탈로그에 저장하지 않는다([REC-001](../REC/REC-001-recommendation-engine.md) Spotify 저장 금지) |
| **전부 실패한 경우** | 한 곡도 보강되지 않으면(Spotify 장애) **후보 앞 20곡을 원본 그대로 응답**하고 캐시 TTL을 **5분**으로 줄인다([WTR-006](./WTR-006-cache-policy-and-no-auto-refresh.md)). 장애 때 0곡 실패로 만들지 않기 위함 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 대부분의 곡에 앨범 아트가 채워지고, 일부 곡은 아트 없이(앱 기본 플레이스홀더) 표시될 수 있습니다.
- 외부 API가 느려도 보강 단계는 3초를 넘기지 않습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 검색 경로의 Last.fm `track.getInfo` 폴백([SRC-006](../SRC/SRC-006-metadata-enrichment-concurrency.md))은 날씨 경로에 적용하지 않습니다.
- **연관 정책 / 안건**:
- [WTR-005: BFF 단일 엔드포인트 수신](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [WTR-010: Last.fm 수신 곡 정제 및 식별자 규칙](./WTR-010-lastfm-track-normalization-and-identity.md)
- [COM-006: 외부 API 호출 타임아웃 및 재시도 표준](../COM/COM-006-external-api-timeout-and-retry.md)
- [COM-007: 서버 Spotify 앱 토큰 관리](../COM/COM-007-server-spotify-token-management.md)
- [WTR-006: 서버 Redis 캐시 및 GPS 격자화](./WTR-006-cache-policy-and-no-auto-refresh.md)
- [SRC-006: 메타데이터 보강 동시성 (검색 경로)](../SRC/SRC-006-metadata-enrichment-concurrency.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF: `domain/src/main/kotlin/com/musicsearch/back/domain/track/TrackMetadataEnricher.kt` (예외 없이 같은 순서로 반환하는 포트), `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/spotify/SpotifyMetadataEnricher.kt` (쿼리, 가수 일치 검증(`artistMatches`, 주 가수명 `primaryArtist`), 필드 매핑, 8개 병렬, 3초 상한)
- 규칙의 출처 (iOS): `MusicSearch/Features/TrackSearch/Shared/Domain/Sources/EnrichTracksUseCaseImpl.swift (쿼리 형식, 큰따옴표 제거)`, `MusicSearch/Core/Infrastructure/Spotify/DTOs/SpotifyDTOs.swift (SpotifyTrackDTO.toDomain: 이미지 첫 번째/마지막)`

### 주요 값 및 원문 표현식
- `쿼리 track:"제목" artist:"가수", limit 1, 병렬 8, 보강 단계 상한 3초`

### 검증 방법
- `infrastructure SpotifyMetadataEnricherTests (주 가수명): feat./ft./featuring(대소문자 무시)과 중복 feat.는 주 가수명으로 비교해 채택, 별칭 차이(Musiq/Musiq Soulchild)는 불일치, 공백이 없는 feat는 자르지 않음, 제거 후 빈 문자열은 불일치. 기능을 꺼서 6건이 실패하는 것을 확인함`
- `infrastructure SpotifyMetadataEnricherTests: 쿼리 형식과 큰따옴표 제거, 제목의 & 인코딩, 가수 일치(대소문자·공백 무시) 시에만 채택, 필드 매핑(spotifyUrl 포함), 결과 없음·5xx·토큰 실패 시 원본 유지와 순서 보존, 상한 초과 곡만 원본 유지, 동시 호출 최대 8개`

### 비고
- `2026-10-17 실측: 20곡 중 4곡이 보강되지 않음. Last.fm은 참여 가수를 가수명 한 줄에 붙이고(예: "Kelly Rowland feat. LiL Playy") Spotify는 가수 목록을 따로 주어 불일치했으므로 feat. 이후를 제거하고 비교하도록 함`
- `가수 별칭 차이(예: Musiq / Musiq Soulchild)는 허용하지 않음. 원본으로 시작하면 허용하는 방식은 다른 가수의 곡에 이미지가 붙는 오탐(Mac / Mac Miller 등)이 생기므로 제외. &나 쉼표로 가수를 쪼개 비교하는 방식도 한 팀의 이름(Simon & Garfunkel)을 깨뜨리므로 보류`
- `iOS 기존 코드는 첫 결과를 검증 없이 채택하여 동명이곡·커버곡의 이미지가 붙을 수 있었음. 날씨 경로는 가수 일치 검증을 추가함`
- `iOS가 앨범명이 있을 때 붙이는 album:"..." 조건은 Last.fm 태그 곡에 앨범명이 없어 쓰지 않음`
- `발매일은 받은 문자열 그대로 응답하고, Spotify 곡 URL은 spotifyUrl로 응답에 포함한다 (WTR-005). 앱이 곡을 탭할 때 Spotify를 다시 검색할 필요가 없어짐`
- `병렬은 JDK 21 가상 스레드 + 세마포어(8)로, 전체 상한은 invokeAll 타임아웃으로 구현. 검색어는 URI 템플릿 변수로 넘겨 &, + 같은 문자도 인코딩됨`

### 변경 이력
- `2026-10-17 BFF 외부 API 연동(Phase 3-4) 정책 보강으로 신설`
- `2026-10-17 BFF 구현 반영 (포트·어댑터 근거 코드와 검증 테스트 기입)`
- `2026-10-17 보강 0곡 결과는 캐시 TTL 5분(WTR-006) 연결`
- `2026-10-17 채우는 필드에 spotifyUrl 추가`
- `2026-10-17 BFF 구현 반영 (spotifyUrl 매핑, 보강 실패 시 원본의 값 유지)`
- `2026-10-18 가수 매칭을 주 가수명(feat., ft., featuring 이후 제거) 기준으로 개선`
- `2026-10-26 후보 30곡 보강, 찾지 못한 곡은 응답에서 제외(응답 시점만 판단), 전부 실패 시 원본 20곡·5분 캐시, Last.fm 이미지 문구 정리 (시뮬 확인 후속)`
</details>
