# MusicSearch 서비스 정책 SSOT (Single Source of Truth)

MusicSearch 프로젝트의 비즈니스 규칙, 제약조건, 사용자 인터랙션 및 시스템 동작을 정의하는 **단일 진실 공급원(SSOT)**입니다.

---

## 1. 번호 체계 및 영역 접두어

모든 정책은 `<접두어>-<세 자리 번호>` 형식의 고유 식별자를 가집니다. 번호는 등록 순서대로 증가하며 절대 재사용하지 않습니다.

| 접두어 | 영역명 | 대상 모듈 | 정책 수 | 폴더 링크 |
| :--- | :--- | :--- | :---: | :--- |
| **`COM`** | 공통 (Common) | `Core` (Util, Infra, Domain) | 4건 | [COM/](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/README.md) |
| **`SRC`** | 트랙 검색 (TrackSearch) | `Features/TrackSearch` | 12건 | [SRC/](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/README.md) |
| **`CHT`** | 차트 (Chart) | `Features/Chart` | 12건 | [CHT/](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/README.md) |
| **`WTR`** | 날씨 추천 (Weather) | `Features/WeatherRecommendation` | 9건 | [WTR/](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/README.md) |
| **`ARC`** | 보관함 (Archive) | `Features/Archive` | 15건 | [ARC/](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/README.md) |
| **`DIG`** | 음악 디깅 (MusicDigging) | `Features/MusicDigging` | 2건 | [DIG/](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/DIG/README.md) |
| **`SET`** | 설정 (Settings) | `Features/Settings` | 1건 | [SET/](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SET/README.md) |
| **합계** | | | **55건** | |

---

## 2. 전체 정책 색인 (Index)

### 📌 공통 (`COM`)
- [**COM-001**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-001-remote-image-loading-retry.md): 원격 이미지 비동기 로딩 및 지연 재시도 (최대 3회, 1초 간격)
- [**COM-002**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-002-global-error-presentation-standard.md): 전역 에러 알럿 프레젠테이션 표준 (ErrorPresentable)
- [**COM-003**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-003-global-loading-indicator-standard.md): 전역 로딩 인디케이터 표준 규격 (LoadingPresentable)
- [**COM-004**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-004-spotify-token-refresh-and-fallback.md): Spotify 자격증명 토큰 자동 갱신 및 웹 Fallback

### 📌 트랙 검색 (`SRC`)
- [**SRC-001**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-001-search-input-validation.md): 검색어 입력 검증 및 공백 처리
- [**SRC-002**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-002-search-input-debounce.md): 검색어 디바운스(0.5초) 및 중복 방지
- [**SRC-003**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-003-search-pagination-limit.md): 1회 검색 페이징 크기 (20건 제한)
- [**SRC-004**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-004-infinite-scroll-trigger.md): 무한 스크롤 트리거(하단 2배 높이) 및 오프셋 계산
- [**SRC-005**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-005-search-source-fallback.md): 검색 소스 폴백 (Spotify → Last.fm)
- [**SRC-006**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-006-metadata-enrichment-concurrency.md): 트랙 메타데이터 보강 동시성 제한 (최대 8개 병렬)
- [**SRC-007**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-007-lastfm-pagination-dummy-filter.md): Last.fm 페이징 변환 및 더미 이미지 필터
- [**SRC-008**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-008-ui-track-deduplication.md): UI DiffableDataSource 중복 트랙 필터링
- [**SRC-009**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-009-search-ui-texts-and-errors.md): 검색 화면 사용자 안내 및 에러 문구 규정
- [**SRC-010**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-010-silent-failure-on-loadmore.md): 무한 스크롤 추가 로드(loadMore) 실패 시 무음 처리
- [**SRC-011**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-011-search-cell-layout-prefetching.md): 검색 셀 레이아웃 규격 및 이미지 프리페칭
- [**SRC-012**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-012-track-selection-digging-routing.md): 트랙 선택 시 디깅 화면 전환 라우팅

### 📌 차트 (`CHT`)
- [**CHT-001**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-001-default-chart-segment.md): 기본 차트 세그먼트(Top Tracks) 및 탭 구성
- [**CHT-002**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-002-segment-cache-and-scroll-restore.md): 세그먼트 전환 인메모리 캐시 및 스크롤 복원
- [**CHT-003**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-003-refresh-cache-invalidation-scope.md): 새로고침 시 캐시 무효화 범위 (활성 탭 한정)
- [**CHT-004**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-004-podium-partitioning-and-threshold.md): 포디움(1~3위) 분할 및 최소 데이터 가드(최소 3개)
- [**CHT-005**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-005-mock-trend-in-production.md): 순위 변동 트렌드 데이터 생성 (임시 난수)
- [**CHT-006**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-006-first-place-artwork-crossfade.md): 1위 항목 배경 블러 크로스페이드 (0.5초)
- [**CHT-007**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-007-crossfade-and-parallax-scroll.md): 스크롤 연동 포디움/리스트 상호 크로스페이드 패럴랙스
- [**CHT-008**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-008-podium-cell-rank-differentiation.md): 포디움 셀 1위 강조 규격 (scale 1.05)
- [**CHT-009**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-009-artist-image-spotify-enrichment.md): 아티스트 이미지 Spotify 비동기 보강 (최대 8개)
- [**CHT-010**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-010-item-selection-spotify-deeplink.md): 차트 항목 탭 시 Spotify 딥링크 연동 및 웹 폴백
- [**CHT-011**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-011-chart-ui-texts-and-errors.md): 차트 사용자 안내 및 에러 문구 규정
- [**CHT-012**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-012-rank-list-cell-layout-truncation.md): 4위 이하 리스트 셀 규격 및 1줄 말줄임

### 📌 날씨 기반 추천 (`WTR`)
- [**WTR-001**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-001-location-permission-handling.md): 위치 권한 요청 및 비동기 상태 판정 (10초 타임아웃)
- [**WTR-002**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-002-location-failure-no-fallback.md): 위치 정보 실패 시 Fallback 부재
- [**WTR-003**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-003-weather-condition-and-temperature.md): OpenWeatherMap 8종 날씨 분류 및 온도 정수 표기
- [**WTR-004**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md): 날씨 상태별 음악 무드 태그 무작위 매핑
- [**WTR-005**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-005-track-fetch-and-metadata-enrichment.md): 추천 트랙 수신 (50곡) 및 메타데이터 보강
- [**WTR-006**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-006-cache-policy-and-no-auto-refresh.md): 화면 캐시, 네트워크 캐시 및 자동 갱신 부재
- [**WTR-007**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-007-error-handling-no-fallback-curation.md): 에러 발생 시 사용자 안내 및 대체 추천 부재
- [**WTR-008**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-008-background-gradient-and-symbol-effects.md): 날씨 상태별 배경 그라데이션 및 심볼 이펙트
- [**WTR-009**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/WTR/WTR-009-unused-ui-components-cleanup.md): 미사용 UI 컴포넌트 잔재 정리

### 📌 보관함 (`ARC`)
- [**ARC-001**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-001-new-track-input-validation.md): 보관함 신규 트랙 필수 입력값 및 유효성 검증 (메모 500자, 이미지 5MB)
- [**ARC-002**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-002-default-metadata-values.md): 신규 트랙 기본 메타데이터 및 기본값 설정 (평점 3.0점)
- [**ARC-003**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-003-duplicate-save-and-unlimited-quota.md): 트랙 중복 저장 허용 및 보관함 총 용량 무제한
- [**ARC-004**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-004-track-edit-mode-handling.md): 트랙 수정(Edit Mode) 처리 정책
- [**ARC-005**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-005-swipe-immediate-deletion.md): 트랙 스와이프 즉시 삭제 및 낙관적 UI 업데이트
- [**ARC-006**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-006-smart-folders-classification.md): 가상 스마트 폴더 4개 분류 체계 (발매연도/청취연도/장르/별점)
- [**ARC-007**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-007-year-folder-hierarchical-drilldown.md): 연도별 폴더의 계층형 3단계 드릴다운 탐색
- [**ARC-008**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-008-main-list-sorting-and-dashboard.md): 보관함 메인 목록 정렬 (청취일 최신순) 및 대시보드 통계
- [**ARC-009**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-009-multi-genre-filter-and-condition.md): 보관함 메인 다중 조건 필터링 및 장르 교집합(AND)
- [**ARC-010**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-010-search-debounce-and-query-limits.md): 보관함 내 검색(300ms) 및 외부 검색(500ms, 20건)
- [**ARC-011**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-011-spotify-exclusive-playlist-export.md): Spotify 단독 연동 및 인증 전제조건
- [**ARC-012**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-012-playlist-naming-and-batch-chunks.md): 플레이리스트 생성 명명 규칙 및 100곡 청크 전송
- [**ARC-013**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-013-export-progress-cancellation-results.md): Export 진행률 UI 표시, 작업 취소 및 완료 결과 안내
- [**ARC-014**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-014-archive-system-alerts-and-texts.md): 보관함 영역 전체 시스템 얼럿 및 에러 문구 규정
- [**ARC-015**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-015-predefined-genres-metadata-scope.md): 13종 기본 추천 장르 및 곡 메타데이터 범위

### 📌 음악 디깅 (`DIG`)
- [**DIG-001**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/DIG/DIG-001-seed-based-recursive-digging.md): 시드 트랙 기반 연쇄 유사 음악 탐색
- [**DIG-002**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/DIG/DIG-002-digging-ui-texts-and-errors.md): 디깅 화면 안내 및 에러 문구 규정

### 📌 설정 (`SET`)
- [**SET-001**](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SET/SET-001-spotify-account-connection.md): Spotify 계정 연동 및 연동 해제 동작

---

## 3. 부속 문서
- [미해결 과제 및 검토 안건](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/open-questions.md) (`open-questions.md`)
- [정책 변경 이력](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHANGELOG.md) (`CHANGELOG.md`)
