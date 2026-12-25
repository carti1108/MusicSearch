# 정책 미해결 과제 및 검토 안건 (Open Questions)

기존 코드베이스 scan을 통해 발견된 의도 불명확, 버그 의심, 기획 확정 필요 항목 목록입니다.
이 안건들은 기획 및 개발 협의를 통해 정책으로 확정되거나 코드가 수정될 예정입니다.

---

## 1. TrackSearch (`SRC`)
- **[OQ-SRC-001] 검색 디바운스 시간 검토 ([SRC-002](./SRC/SRC-002-search-input-debounce.md))**: 현재 코드는 0.5초 디바운스로 설정되어 있음. 모바일 검색 표준 UX(0.3초) 대비 반응 지연이 체감될 수 있어 0.3초로 단축할지 검토 필요.
- **[OQ-SRC-004] 무한 스크롤(loadMore) 실패 시 무음 처리 ([SRC-010](./SRC/SRC-010-silent-failure-on-loadmore.md))**: 첫 검색 실패는 알럿이 뜨지만 스크롤 중 추가 로드 실패 시 아무런 알럿/토스트 없이 에러가 무시됨. 재시도 토스트나 인디케이터 추가 검토.
- **[OQ-SRC-005] 음악 인식 진입 위치 ([SRC-013](./SRC/SRC-013-music-recognition.md), #116)**: 기본값으로 곡·앨범 검색 화면의 검색창 오른쪽에 둠. 아카이브 홈에서 바로 열면 한 번 덜 누르지만 홈 버튼이 하나 늘어남. 홈에도 둘지 확인 필요.
- **[OQ-SRC-006] 듣는 시간 15초의 경계 ([SRC-013](./SRC/SRC-013-music-recognition.md), #115)**: 15초는 인식기를 부른 때부터 세므로 처음 뜨는 마이크 권한 창에 답하는 시간도 들어감. 인식기가 듣기 시작한 때를 알려 줘야 뺄 수 있음. 앱은 백그라운드 오디오(`UIBackgroundModes: audio`)를 켜 두어서, 듣는 중 앱을 나가면 15초까지 계속 들을 수 있음. 나가는 즉시 멈출지 ShazamKit 구현(#115) 때 정해야 함.
- **[OQ-SRC-007] 인식 기록 ([SRC-013](./SRC/SRC-013-music-recognition.md), #116)**: 기본값으로 남기지 않음. 인식만 하고 기록하지 않은 곡을 나중에 다시 보고 싶은지, 남긴다면 크레이트([DIG-004](./DIG/DIG-004-crate.md))에 담을지 확인 필요.
- **[OQ-SRC-008] 카탈로그에 없는 곡 ([SRC-013](./SRC/SRC-013-music-recognition.md), #116)**: 곡은 알아냈지만 검색이 0건이면 지금은 제목·아티스트만 보이고 [다시 듣기]를 둠. 그 제목·아티스트로 채운 새 기록 시트를 열어 줄지 확인 필요.

---

## 2. Chart (`CHT`) — 도메인 폐기 (2026-12-03, ADR-0014)
- ✅ **[OQ-CHT-001] 새로고침 시 타 세그먼트 캐시 유지 — 종료됨 (2026-12-03, `CHT` 도메인 폐기)** ([CHT-003](./CHT/CHT-003-refresh-cache-invalidation-scope.md))
- ✅ **[OQ-CHT-002] 차트 아이템 3개 미만 시 화면 공백 — 종료됨 (2026-12-03, `CHT` 도메인 폐기)** ([CHT-004](./CHT/CHT-004-podium-partitioning-and-threshold.md))
- ✅ **[OQ-CHT-003] 프로덕션 코드의 순위 변동 난수 생성 — 종료됨 (2026-12-03, `CHT` 도메인 폐기)** ([CHT-005](./CHT/CHT-005-mock-trend-in-production.md))

---

## 3. WeatherRecommendation (`WTR`) — 도메인 폐기 (2026-12-03, ADR-0014)
- ✅ **[OQ-WTR-001] 위치 권한 미결정 시 무한 폴링 위험 — 종료됨 (2026-12-03, `WTR` 도메인 폐기)** ([WTR-001](./WTR/WTR-001-location-permission-handling.md))
- ✅ **[OQ-WTR-002] 위치 권한 거부 시 기본 도시 Fallback 부재 — 종료됨 (2026-12-03, `WTR` 도메인 폐기)** ([WTR-002](./WTR/WTR-002-location-failure-no-fallback.md))
- ✅ **[OQ-WTR-003] 날씨 장르 랜덤 매핑 및 기온/계절 미반영 — 해소됨 (2026-10-25) ([WTR-004](./WTR/WTR-004-weather-to-mood-tag-random-mapping.md))**: 기온 구간·시간대를 포함한 무드 규칙 표로 개정 ([REC-001](./REC/REC-001-recommendation-engine.md)). (기존 내용: 동일한 맑은 날씨라도 새로고침할 때마다 전혀 다른 분위기의 태그가 무작위 선택되며, 영하 15도 겨울에도 "summer" 태그가 선택될 수 있음. 기온 연계 및 큐레이션 일관성 검토.)
- ✅ **[OQ-WTR-004] Last.fm 50곡 전량에 대해 Spotify 8개 병렬 호출 부하 — 해소됨 (2026-10-16) ([WTR-005](./WTR/WTR-005-track-fetch-and-metadata-enrichment.md))**: BFF 도입으로 정제 곡 수를 20곡으로 줄이고 보강을 서버가 수행하도록 개정. ([ADR-0001](../adr/ADR-0001-bff-and-redis-cache.md))
- ✅ **[OQ-WTR-005] 에러 시 대체 플레이리스트 부재 — 종료됨 (2026-12-03, `WTR` 도메인 폐기)** ([WTR-007](./WTR/WTR-007-error-handling-no-fallback-curation.md))

---

## 4. Archive (`ARC`)
- ✅ **[OQ-ARC-001] 동일 곡 중복 저장 무제한 허용 — 해소됨 (2026-12-12, [ARC-003](./ARC/ARC-003-duplicate-save-and-unlimited-quota.md))**: 같은 기록(종류+제목+아티스트)은 하나만 두고, 다시 저장하려 하면 기존 기록을 엶. (기존 내용: 이미 보관함에 존재하는 곡을 다시 추가하더라도 아무런 경고 없이 매번 새 UUID로 중복 저장됨. 다회 청취 기록 목적의 의도된 사양인지, 중복 체크가 필요한지 확인 필요. (※ 서버 동기화 시 복합 식별자 매핑은 [ARC-018](./ARC/ARC-018-archive-client-server-sync.md)에 연계)
- **[OQ-ARC-002] 트랙 삭제 시 확인 팝업 부재 ([ARC-005](./ARC/ARC-005-swipe-immediate-deletion.md))**: 스와이프 후 삭제 시 확인 얼럿이나 Undo 없이 즉시 로컬 DB에서 삭제되어 오동작 시 복구가 어려움.
- ✅ **[OQ-ARC-003] 커스텀 폴더 기능 미구현/잔재 코드 — 해소됨 (2026-12-11, [ARC-017-D](./ARC/ARC-017-custom-tagging-system.md))**: `FolderType.custom`을 태그별 폴더로 바꿈. (기존 내용: `FolderType.custom` 정의 및 Repository 분기가 존재하나 사용자 수동 폴더 생성 기능이 UI/Reducer에 없음. 스마트 폴더 4종만 지원할지 향후 추가할지 결정 필요.)
- **[OQ-ARC-004] 다중 장르 필터의 교집합(AND) 조건 ([ARC-009](./ARC/ARC-009-multi-genre-filter-and-condition.md))**: 복수 장르 선택 시 `allSatisfy`로 필터링되어 "Pop이면서 동시에 Rock"인 곡만 노출되어 대다수 0건이 됨. 일반적인 다중 필터(OR: Pop 또는 Rock)로 수정할지 확인 필요.
- ✅ **[OQ-ARC-005] 플레이리스트 Export 치명적 오류 무시 버그 — 해소됨 (2026-12-25, [ARC-013](./ARC/ARC-013-export-progress-cancellation-results.md))**: 토큰이 없거나 플레이리스트를 만들지 못하면 `내보내기 실패` 알럿을 띄움(#111). (기존 내용: Spotify 플레이리스트 생성 실패 시 에러가 아닌 "성공: 0곡, 실패: 0곡 완료" 얼럿이 표시되는 버그 존재.)
- **[OQ-ARC-006] Apple Music 연동 범위 ([ARC-011](./ARC/ARC-011-spotify-exclusive-playlist-export.md))**: 외부 플랫폼 연동으로 Apple Music(MusicKit)이 언급되었으나 코드는 Spotify 단독 연동임. 향후 추가 스펙인지 여부 확인 필요.
- **[OQ-ARC-007] 이름에 쉼표가 든 아티스트 집계 ([ARC-024](./ARC/ARC-024-top-artist-stats.md))**: 기록은 아티스트를 `, `로 이은 글자 하나로 저장해서, `Tyler, The Creator` 같은 이름이 통계에서 둘로 나뉨. 기록에 아티스트 이름 목록을 따로 저장(스키마 변경)할지 검토 필요.

---

## 5. Settings (`SET`)
- **[OQ-SET-001] 설정 화면 일반 설정 항목 부재 ([SET-001](./SET/SET-001-spotify-account-connection.md))**: 현재 설정 화면에는 Spotify 연동/해제만 존재하며 캐시 삭제, 앱 버전 표시, 테마 설정, 오픈소스 라이선스 등의 일반적인 설정 메뉴가 없음. 2026-12-14 #59: 첫 버전은 음악 앱 선택과 Spotify 연결 두 항목만 두기로 함(일반 항목은 계속 열어 둠).

---

## 6. Common (`COM`)
- **[OQ-COM-001] 클라이언트 잔존 자격증명 ([COM-005](./COM/COM-005-external-api-credential-hiding.md))**: Last.fm 키는 [ADR-0018](../adr/ADR-0018-client-itunes-search-and-remove-lastfm.md)에 따라 앱에서 제거하고, 외부 곡·앨범 검색은 키가 필요 없는 iTunes Search로 바뀜. 고른 음악 앱 링크 보강과 Spotify 플레이리스트 내보내기 경로에 `SPOTIFY_CLIENT_*`가 남아 있음. 이 경로의 BFF 이관 범위와 시점 결정 필요.
- **[OQ-COM-002] 배포 전 검색·인식을 Apple로 전환 ([ADR-0025](../adr/ADR-0025-spotify-search-via-backend-until-release.md), [#98](https://github.com/carti1108/MusicSearch/issues/98))**: 곡·앨범 검색은 공개 배포 전까지 백엔드 경유 Spotify 검색을 쓴다(Spotify 개인용 등급: 개인·비상업, 최대 5명). 공개 배포를 준비하며 Apple 개발자 계정을 만들 때 검색을 MusicKit으로, 음악 인식을 ShazamKit(#72)으로 옮기고 백엔드 Spotify 검색·보강과 앱 Spotify 내보내기(#76)를 정리한다. ARC-010·COM-009를 함께 고친다.

---

## 7. GenreMap (`MAP`)
- **[OQ-MAP-001] 장르 맵 로딩 실패 문구 ([MAP-001](./MAP/MAP-001-2d-spatial-genre-map.md))**: Shared는 지도 로딩 실패에 '지도를 불러오지 못했습니다.'와 다시 시도를 임시로 쓴다. 문구와 다시 시도 노출 여부 확정 필요. (옛 크레이트의 실패 문구는 화면이 없어져 뺌. 세부장르 디깅의 문구는 [MAP-002-G](./MAP/MAP-002-subgenre-crate-listening-and-archiving.md)에서 정함, 2026-12-25)

---

## 8. Digging (`DIG`)
`#109`에서 정하지 않은 것들이다. 괄호 안 이슈를 구현하기 전에 정한다.
- ✅ **[OQ-DIG-001] 발매 연결 기준과 후보 없음 — 해소됨 (2026-12-25, [DIG-006](./DIG/DIG-006-release-linking.md), #119)**: 아티스트·앨범 이름이 같은 발매가 하나뿐이면 자동 연결(대소문자·공백 무시), 여러 개거나 앨범 이름이 없으면 후보에서 고름, 후보가 없으면 아티스트 갈래만 빈 상태. 크레이트에 담은 곡의 연결은 OQ-DIG-009로 나눔. (기존 내용: 후보가 "하나로 확실하다"고 보는 기준(대소문자·공백 무시, 앨범 이름이 없는 기록 등)과, 후보가 없을 때 디깅을 멈출지 샘플 원곡 갈래만 보일지.)
- ✅ **[OQ-DIG-002] 샘플 원곡 칸의 형식 — 해소됨 (2026-12-25, [DIG-007](./DIG/DIG-007-sample-source-input.md), #118)**: 아티스트·곡 제목 두 칸, 각 100자, 기록마다 하나, 곡·앨범 기록 모두. (기존 내용: 제목·아티스트를 나눠 받을지 한 줄로 받을지, 여러 개를 적을 수 있는지, 글자 수 제한, 앨범 기록에도 둘지. 적은 글에서 원곡의 발매를 어떻게 찾을지도 이 형식에 달려 있음.)
- ✅ **[OQ-DIG-003] 크레이트에 같은 곡 담기 — 해소됨 (2026-12-25, [DIG-004](./DIG/DIG-004-crate.md), #118)**: 처음 담은 항목과 경로를 유지하고, 이미 기록한 곡도 담되 "기록됨"으로 표시. (기존 내용: 이미 크레이트에 있는 곡을 다른 경로로 또 담을 때 하나로 둘지(발견 경로는 처음 것인지 나중 것인지), 이미 아카이브에 기록한 곡도 담을 수 있는지.)
- ✅ **[OQ-DIG-004] 발견 경로 표시와 출발점 삭제 — 해소됨 (2026-12-25, [DIG-005](./DIG/DIG-005-discovery-path.md), #118)**: 크레이트 항목과 기록 상세에 읽기 전용으로 보이고, 출발점을 지우거나 고쳐도 담은 시점의 글자를 유지. (기존 내용: 발견 경로를 어느 화면에 보일지, 사용자가 고치거나 지울 수 있는지, 출발점이 된 기록을 지우거나 이름을 고치면 경로를 어떻게 둘지.)
- ✅ **[OQ-DIG-005] 발매에서 듣고 담을 곡 — 해소됨 (2026-12-25, [DIG-003](./DIG/DIG-003-clue-digging-flow.md), #124)**: 발매를 누르면 수록곡 목록이 펼쳐지고, 곡마다 30초 미리듣기와 크레이트 담기를 둠(DIG-003-H). (기존 내용: 갈래에는 발매(앨범)가 나오는데 미리듣기와 크레이트는 곡 단위임. 발매에서 어느 곡을 들려줄지, 수록곡 목록을 보일지 정해야 함.)
- ✅ **[OQ-DIG-006] 앨범 기록에서 시작하기 — 해소됨 (2026-12-25, [DIG-003](./DIG/DIG-003-clue-digging-flow.md), #124)**: 앨범 기록에도 `여기서 디깅`을 둠(DIG-003-A). (기존 내용: `#109`는 기록한 곡에서 시작한다고만 정함. 앨범 기록([ARC-019](./ARC/ARC-019-album-track-archive-and-anchor.md))에도 `여기서 디깅`을 둘지.)
- ✅ **[OQ-DIG-007] 디깅 화면 문구 — 해소됨 (2026-12-25, [DIG-003](./DIG/DIG-003-clue-digging-flow.md), #124)**: 불러오기 실패와 요청 한도 초과는 문구와 `다시 시도`(DIG-003-I), 0건·샘플 원곡 미입력·빈 크레이트는 빈 상태 문구(DIG-003-J). (기존 내용: 불러오기 실패, 요청 한도 초과, 갈래에 발매가 0건일 때, 샘플 원곡을 적지 않았을 때, 크레이트가 비었을 때의 문구와 다시 시도 노출 여부.)
- **[OQ-DIG-008] 옛 디깅을 가리키는 정책과 API ([DIG-001](./DIG/DIG-001-seed-based-recursive-digging.md))**: DIG-001 폐기로 유사곡 API `GET /api/v1/curation/similar`([REC-001-G](./REC/REC-001-recommendation-engine.md))를 부르는 앱 코드가 없음. API와 REC-001-G를 지울지는 서버 결정과 함께 정함. 삭제된 디깅 화면을 설명하는 [SRC-012](./SRC/SRC-012-track-selection-digging-routing.md)의 폐기, [ARC-016](./ARC/ARC-016-no-collision-one-touch-bookmark.md)·[COM-009](./COM/COM-009-global-audio-preview.md)의 "디깅 시드 교체" 문구 정리도 필요.
- ✅ **[OQ-DIG-009] 크레이트에 담은 곡의 발매 연결 — 해소됨 (2026-12-25, [DIG-006](./DIG/DIG-006-release-linking.md), #110)**: 담을 때 이미 아는 발매 ID와 아티스트 ID를 같이 넣고, 다시 디깅할 때 연결 단계를 건너뛰어 바로 단서 화면으로 감(DIG-006-G). (기존 내용: 크레이트에 담은 곡에서 다시 디깅할 때도 발매 연결이 필요한지, 담을 때 이미 아는 발매 ID를 크레이트 항목에 같이 넣어 연결을 건너뛸지 정해야 함.)
- ✅ **[OQ-DIG-010] 크레이트를 여는 곳 — 해소됨 (2026-12-25, [DIG-004](./DIG/DIG-004-crate.md), #110)**: 아카이브 탭 상단에 담은 곡 수 배지가 달린 크레이트 버튼을 둠(DIG-004-J). 디깅 화면의 버튼도 그대로 둠. (기존 내용: 디깅 화면 오른쪽 위 `크레이트` 버튼으로만 열 수 있어, 담아 둔 곡을 다시 보려면 먼저 아무 기록에서나 디깅을 시작해야 함. 아카이브 홈 등에서 바로 여는 버튼을 둘지.)
