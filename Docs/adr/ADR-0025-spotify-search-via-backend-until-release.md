# [ADR-0025] 공개 배포 전까지 곡·앨범 검색을 백엔드 경유 Spotify로 (ADR-0018 대체)

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-12-15 | `Back` (`:api` 검색, `:domain` 포트, `:infrastructure` Spotify 어댑터), `Shared` (`Core/Data/Search`, `Core/Infrastructure/Search`, `App`) | [ARC-010](../policies/ARC/ARC-010-search-debounce-and-query-limits.md), [COM-009](../policies/COM/COM-009-global-audio-preview.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md), [ARC-023](../policies/ARC/ARC-023-listen-in-music-app.md) |

---

## 1. 배경
- [ADR-0018](./ADR-0018-client-itunes-search-and-remove-lastfm.md)에서 앱의 곡·앨범 검색을 iTunes Search API 하나로 옮겼다. 써 보니 검색 정확도가 낮아 찾는 곡이 위에 오지 않는 일이 잦았다.
- 앱의 주 목적은 나만의 아카이브다. 지금은 공개 배포 전이고 쓰는 사람은 나 혼자다.
- 백엔드에는 이미 Spotify Client Credentials 토큰 관리([COM-007](../policies/COM/COM-007-server-spotify-token-management.md))와 Spotify 검색 호출(추천 곡 보강, [ADR-0013](./ADR-0013-music-app-links-and-optional-artwork.md))이 있다.
- Spotify Web API 조건(2026-12-15 확인, Access tiers 문서):
  - 새 앱은 개인용(Personal) 등급으로 시작한다. "개인·비상업 프로젝트"용이고 앱 주인 외 최대 5명이 쓸 수 있으며 앱 주인은 Premium이 필요하다.
  - 모든 Spotify 사용자에게 내놓으려면 비즈니스 등급이 필요하다. 등록된 사업자, 사업자 인증, 연동 승인이 조건이다.
  - 2026-02부터 `GET /search`의 `limit` 최대값이 50에서 10으로 줄었다.
- Spotify는 새 앱에 30초 미리듣기 주소를 주지 않는다.

## 2. 결정
1. 앱의 곡·앨범 검색 출처를 **백엔드를 거친 Spotify 검색**으로 바꾼다. 키는 서버에만 둔다([COM-005](../policies/COM/COM-005-external-api-credential-hiding.md)).
   - 곡·앨범 각 최대 20건. Spotify `limit=10`으로 `offset` 0·10 두 페이지를 동시에 받아 합친다.
   - `market`은 기기 지역. 다른 국가로 다시 찾지 않는다.
   - 앨범 수록곡은 Spotify 앨범 수록곡 API로 가져온다.
2. 앱은 `MusicCatalog` 포트를 그대로 두고 구현만 바꾼다. 검색 결과의 provider 키는 `spotify`다. 이미 저장된 기록의 `itunes` ID는 그대로 둔다.
3. 30초 미리듣기는 iTunes에서 따로 찾는다. 재생을 누를 때 `제목 아티스트`로 iTunes Search를 1회 조회한다([COM-009](../policies/COM/COM-009-global-audio-preview.md)).
4. 이 결정은 **공개 배포 전까지**만 유효하다. 전환 조건은 4절에 둔다.

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **iTunes Search 유지 (+ 검색어 다듬기)** | 계정·키 없이 배포 가능 | 정확도 문제가 그대로 남는다 |
| **Apple Music API (MusicKit)** | 공식 카탈로그 검색이라 정확하고 공개 배포 가능 | Apple 개발자 계정(연 $99)이 필요하다. 배포 단계에서 계정을 만들 때 옮긴다 |
| **Deezer API** | 무료, 키 없음 | 상업 배포는 별도 계약이 필요하다. Spotify·Apple Music ID 어느 쪽으로도 이어지지 않아 바로 듣기가 늘 검색 화면이 된다 |
| **앱에서 Spotify를 직접 호출** | 서버 작업이 없다 | 키가 앱에 남는다(COM-005 위반). 앱의 Spotify 로그인은 내보내기용이라 검색에 쓰면 로그인이 필수가 된다 |
| **백엔드 경유 Spotify 검색 (채택)** | 정확도가 높다. 이미 있는 토큰·검색 코드를 쓴다. Spotify 기록은 바로 듣기가 곡 화면으로 열린다 | 개인용 등급이라 공개 배포에 쓸 수 없다. 미리듣기를 위해 iTunes를 한 번 더 부른다. Spotify를 고른 기록을 Apple Music으로 들으면 검색 화면이 된다 |

## 4. 전환 조건 (배포 단계)
- **시점**: 공개 배포를 준비하며 Apple 개발자 계정을 만들 때.
- **할 일** ([#98](https://github.com/carti1108/MusicSearch/issues/98)):
  - 검색을 MusicKit(Apple Music API)으로 전환한다. `MusicCatalog` 구현만 바꾸고 provider 키는 `apple-music`.
  - 음악 인식은 ShazamKit으로 한다(#72).
  - 백엔드 Spotify 검색 API와 Spotify 보강(`SpotifyMetadataEnricher`)을 끄거나 지운다.
  - 앱의 Spotify 로그인 내보내기를 둘지 정한다(#76).
- **이유**: Spotify 개인용 등급은 공개 배포를 허용하지 않는다.

## 5. 트레이드오프
| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 검색 정확도. Spotify 기록의 곡 화면 바로 열기. 포트 뒤에 두어 배포 때 구현 하나만 바꾸면 된다 |
| **감수하는 것** | 검색 한 번에 Spotify 4회 호출(곡·앨범 × 2페이지). 백엔드가 없으면 검색이 안 된다. 미리듣기용 iTunes 추가 호출. 배포 전에 한 번 더 옮겨야 한다 |
