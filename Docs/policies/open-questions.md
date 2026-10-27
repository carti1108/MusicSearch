# 정책 미해결 과제 및 검토 안건 (Open Questions)

기존 코드베이스 scan을 통해 발견된 의도 불명확, 버그 의심, 기획 확정 필요 항목 목록입니다.
이 안건들은 기획 및 개발 협의를 통해 정책으로 확정되거나 코드가 수정될 예정입니다.

---

## 1. TrackSearch (`SRC`)
- **[OQ-SRC-001] 검색 디바운스 시간 검토 ([SRC-002](./SRC/SRC-002-search-input-debounce.md))**: 현재 코드는 0.5초 디바운스로 설정되어 있음. 모바일 검색 표준 UX(0.3초) 대비 반응 지연이 체감될 수 있어 0.3초로 단축할지 검토 필요.
- **[OQ-SRC-002] 검색 결과 0건 시 Last.fm 폴백 의도 ([SRC-005](./SRC/SRC-005-search-source-fallback.md))**: Spotify 호출 '에러'가 아니라 '정상 결과 0건'일 때도 Last.fm으로 자동 폴백하고 있음. Spotify에 결과가 없으면 Last.fm을 찾는 동작이 의도된 정책인지, 에러 시에만 폴백해야 하는지 확인 필요.
- **[OQ-SRC-003] DiffableDataSource 중복 트랙 표시 버그 ([SRC-008](./SRC/SRC-008-ui-track-deduplication.md))**: Last.fm 검색 결과 매핑 시 `mbid`가 없으면 매번 임의 `UUID().uuidString`을 발급받음. 이로 인해 제목과 가수가 동일한 중복 트랙이라도 UI DiffableDataSource의 `seen` Set 필터를 통과하여 중복 노출되는 문제 발생. Track 식별 기준 정립 필요. (※ 추천 경로(날씨·디깅 API)는 [WTR-010](./WTR/WTR-010-lastfm-track-normalization-and-identity.md)의 결정적 id 규칙으로 해소됨, 검색 경로는 미해결)
- **[OQ-SRC-004] 무한 스크롤(loadMore) 실패 시 무음 처리 ([SRC-010](./SRC/SRC-010-silent-failure-on-loadmore.md))**: 첫 검색 실패는 알럿이 뜨지만 스크롤 중 추가 로드 실패 시 아무런 알럿/토스트 없이 에러가 무시됨. 재시도 토스트나 인디케이터 추가 검토.

---

## 2. Chart (`CHT`)
- **[OQ-CHT-001] 새로고침 시 타 세그먼트 캐시 유지 ([CHT-003](./CHT/CHT-003-refresh-cache-invalidation-scope.md))**: 당겨서 새로고침 시 현재 활성 탭(예: Top Tracks)의 캐시만 비워지고 다른 탭(Top Artists)은 과거 데이터가 유지됨. 전체 차트 동기화를 위해 모든 탭 캐시를 함께 무효화할지 결정 필요.
- **[OQ-CHT-002] 차트 아이템 3개 미만 시 화면 공백 ([CHT-004](./CHT/CHT-004-podium-partitioning-and-threshold.md))**: `allItems.count >= 3` 가드로 인해 API 응답이 1~2개 곡만 올 경우 에러가 아님에도 화면 전체가 공백으로 유지됨. 1~2개 곡에 대한 Fallback UI 필요.
- **[OQ-CHT-003] 프로덕션 코드의 순위 변동 난수 생성 ([CHT-005](./CHT/CHT-005-mock-trend-in-production.md))**: `Int.random(in: -5...5)`를 사용하여 가짜 순위 변동을 생성 중임. Last.fm API에 트렌드 데이터가 없으므로 고정값("-")으로 표기하거나 트렌드 뷰를 숨기는 것으로 정리 필요.

---

## 3. WeatherRecommendation (`WTR`)
- **[OQ-WTR-001] 위치 권한 미결정 시 무한 폴링 위험 ([WTR-001](./WTR/WTR-001-location-permission-handling.md))**: `locationPermission == .notDetermined`일 때 500ms 간격으로 while 루프를 도는데, 권한 팝업을 띄워둔 채 사용자가 응답하지 않으면 무한 대기할 수 있음. 타임아웃 제한 필요.
- **[OQ-WTR-002] 위치 권한 거부 시 기본 도시 Fallback 부재 ([WTR-002](./WTR/WTR-002-location-failure-no-fallback.md))**: 위치 권한 거부나 GPS 실패 시 기본 도시(예: 서울 시청 좌표)로 대체 추천을 제공하지 않고 즉시 화면 전체가 에러로 차단됨. Fallback 정책 도입 검토.
- ✅ **[OQ-WTR-003] 날씨 장르 랜덤 매핑 및 기온/계절 미반영 — 해소됨 (2026-10-25) ([WTR-004](./WTR/WTR-004-weather-to-mood-tag-random-mapping.md))**: 기온 구간·시간대를 포함한 무드 규칙 표로 개정 ([REC-001](./REC/REC-001-recommendation-engine.md)). (기존 내용: 동일한 맑은 날씨라도 새로고침할 때마다 전혀 다른 분위기의 태그가 무작위 선택되며, 영하 15도 겨울에도 "summer" 태그가 선택될 수 있음. 기온 연계 및 큐레이션 일관성 검토.)
- ✅ **[OQ-WTR-004] Last.fm 50곡 전량에 대해 Spotify 8개 병렬 호출 부하 — 해소됨 (2026-10-16) ([WTR-005](./WTR/WTR-005-track-fetch-and-metadata-enrichment.md))**: BFF 도입으로 정제 곡 수를 20곡으로 줄이고 보강을 서버가 수행하도록 개정. ([ADR-0001](../adr/ADR-0001-bff-and-redis-cache.md))
- **[OQ-WTR-005] 에러 시 대체 플레이리스트 부재 ([WTR-007](./WTR/WTR-007-error-handling-no-fallback-curation.md))**: 일시적 날씨 API 장애 시 빈 화면만 노출되어 첫 화면 이탈률이 높아짐. Top Chart 등 대체 큐레이션 제공 검토.

---

## 4. Archive (`ARC`)
- **[OQ-ARC-001] 동일 곡 중복 저장 무제한 허용 ([ARC-003](./ARC/ARC-003-duplicate-save-and-unlimited-quota.md))**: 이미 보관함에 존재하는 곡을 다시 추가하더라도 아무런 경고 없이 매번 새 UUID로 중복 저장됨. 다회 청취 기록 목적의 의도된 사양인지, 중복 체크가 필요한지 확인 필요. (※ 서버 동기화 시 복합 식별자 매핑은 [ARC-018](./ARC/ARC-018-archive-client-server-sync.md)에 연계)
- **[OQ-ARC-002] 트랙 삭제 시 확인 팝업 부재 ([ARC-005](./ARC/ARC-005-swipe-immediate-deletion.md))**: 스와이프 후 삭제 시 확인 얼럿이나 Undo 없이 즉시 로컬 DB에서 삭제되어 오동작 시 복구가 어려움.
- **[OQ-ARC-003] 커스텀 폴더 기능 미구현/잔재 코드 ([ARC-006](./ARC/ARC-006-smart-folders-classification.md))**: `FolderType.custom` 정의 및 Repository 분기가 존재하나 사용자 수동 폴더 생성 기능이 UI/Reducer에 없음. 스마트 폴더 4종만 지원할지 향후 추가할지 결정 필요.
- **[OQ-ARC-004] 다중 장르 필터의 교집합(AND) 조건 ([ARC-009](./ARC/ARC-009-multi-genre-filter-and-condition.md))**: 복수 장르 선택 시 `allSatisfy`로 필터링되어 "Pop이면서 동시에 Rock"인 곡만 노출되어 대다수 0건이 됨. 일반적인 다중 필터(OR: Pop 또는 Rock)로 수정할지 확인 필요.
- **[OQ-ARC-005] 플레이리스트 Export 치명적 오류 무시 버그 ([ARC-013](./ARC/ARC-013-export-progress-cancellation-results.md))**: Spotify 플레이리스트 생성 실패 시 에러가 아닌 "성공: 0곡, 실패: 0곡 완료" 얼럿이 표시되는 버그 존재.
- **[OQ-ARC-006] Apple Music 연동 범위 ([ARC-011](./ARC/ARC-011-spotify-exclusive-playlist-export.md))**: 외부 플랫폼 연동으로 Apple Music(MusicKit)이 언급되었으나 코드는 Spotify 단독 연동임. 향후 추가 스펙인지 여부 확인 필요.

---

## 5. Settings (`SET`)
- **[OQ-SET-001] 설정 화면 일반 설정 항목 부재 ([SET-001](./SET/SET-001-spotify-account-connection.md))**: 현재 설정 화면에는 Spotify 연동/해제만 존재하며 캐시 삭제, 앱 버전 표시, 테마 설정, 오픈소스 라이선스 등의 일반적인 설정 메뉴가 없음.

---

## 6. Common (`COM`)
- **[OQ-COM-001] 클라이언트 잔존 자격증명 ([COM-005](./COM/COM-005-external-api-credential-hiding.md))**: BFF 은닉은 날씨 추천 경로부터 적용되며, 트랙 검색(SRC)·차트(CHT) 등 미이관 경로는 iOS가 Last.fm과 Spotify를 직접 호출하므로 두 서비스의 자격증명이 앱에 남아있음. (날씨 키는 iOS 연동으로 앱에서 제거됨, 디깅은 2026-10-27 #7에서 BFF로 이관) BFF 이관 범위와 시점 결정 필요.
