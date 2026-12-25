# 📚 MusicSearch 서비스 정책 SSOT (Single Source of Truth)

MusicSearch 프로젝트(iOS 클라이언트 및 백엔드)의 비즈니스 규칙, 제약조건, 사용자 인터랙션 및 시스템 동작을 정의하는 **단일 진실 공급원(SSOT)**입니다.

---

## 🗺️ 서비스 도메인 맵 & 데이터 흐름

```mermaid
flowchart TD
    subgraph 탐색영역["🔍 음악 탐색 및 추천"]
        SRC["<b>SRC 트랙 검색</b><br/>Spotify/Last.fm 폴백<br/>디바운스 & 무한스크롤"]
        DIG["<b>DIG 크레이트 디깅</b><br/>기록한 곡에서 단서 따라가기"]
        CHT["<b>CHT 음원 차트</b><br/>포디움 시상대 & 패럴랙스<br/>Spotify 딥링크"]
        WTR["<b>WTR 날씨 추천</b><br/>위치 기반 8종 날씨<br/>BFF 20곡 큐레이션 & Redis 캐시"]
    end

    subgraph 보관및설정["📦 보관 및 연동"]
        ARC["<b>ARC 보관함</b><br/>SwiftData 로컬 영구 저장<br/>4대 가상 스마트 폴더<br/>플레이리스트 Export"]
        SET["<b>SET 설정</b><br/>음악 앱 선택 · Spotify OAuth 연동/해제"]
    end

    subgraph 전역공통["⚙️ 전역 공통"]
        COM["<b>COM 공통 인프라</b><br/>Kingfisher 이미지 다운샘플링/재시도<br/>ErrorPresentable 전역 알럿<br/>LoadingPresentable 인디케이터<br/>서버 외부 API 자격증명 은닉"]
    end

    ARC -->|여기서 디깅| DIG
    MAP -->|세부장르에서 디깅| DIG
    SRC & DIG & CHT & WTR -->|트랙 추가| ARC
    ARC -->|플레이리스트 내보내기| SET
    COM -.-> 탐색영역 & 보관및설정
```

---

## 1. 도메인별 정책 허브 및 현황

각 도메인 폴더의 `README.md`는 **핵심 사용자 흐름도(Mermaid)**와 **정책 종합 요약표(Policy Matrix)**를 포함하고 있어, 개별 문서를 일일이 열지 않고도 해당 도메인의 정책을 한눈에 파악할 수 있습니다.

| 접두어 | 도메인명 | 대상 모듈 | 정책 수 | 핵심 기능 요약 | 도메인 가이드 (Hub) |
| :---: | :--- | :--- | :---: | :--- | :---: |
| **`ARC`** | **보관함** (Archive · 홈) | `Shared/Core`, `Features/Archive` | **24건** | 곡·앨범 연결 아카이빙, 다계층 세부장르 확정, 커스텀 태그, 동기화 | [**ARC 가이드 ➔**](./ARC/README.md) |
| **`MAP`** | **취향 지도** (TasteMap) | `Shared/Features/TasteMap`, `Back` | **활성 2건** | EverySound식 2D 공간 타이포그래피 장르 맵, 세부장르에서 커버 넘기며 디깅 | [**MAP 가이드 ➔**](./MAP/README.md) |
| **`REC`** | **장르 그래프 엔진** (Genre Graph) | `Back` (`:domain`, `:infrastructure`) | **1건** | 순수 다계층 장르 그래프(무드 제거), 2D 좌표 자동 산출, 크레이트·세부장르 제안 | [**REC 가이드 ➔**](./REC/README.md) |
| **`SRC`** | **트랙·앨범 검색** (TrackSearch) | `Features/TrackSearch` | **활성 11건 / 폐기 2건** | 0.5초 디바운스, 백엔드 경유 Spotify 단일 출처(ADR-0025), 음악 인식, 아카이브 기록 진입 | [**SRC 가이드 ➔**](./SRC/README.md) |
| **`COM`** | **전역 공통** (Common) | `Core` (Audio, Infra), `Back` | **9건** | 원격 이미지 재시도, ErrorPresentable, 서버 자격증명 은닉, 30초 오디오 미리듣기 | [**COM 가이드 ➔**](./COM/README.md) |
| **`DIG`** | **크레이트 디깅** (Digging) | `Shared/Features`, `Shared/Core` (크레딧 갈래만 구현 예정) | **활성 5건 / 폐기 2건** | 기록한 곡에서 단서 따라가기, 크레이트, 발견 경로, 발매 연결, 샘플 원곡 입력 | [**DIG 가이드 ➔**](./DIG/README.md) |
| **`SET`** | **설정** (Settings) | `Features/Settings` | **3건** | 곡을 열 음악 앱 선택, Spotify OAuth 계정 연동 및 해제 | [**SET 가이드 ➔**](./SET/README.md) |
| **`CHT`** | ~~음원 차트~~ *(폐기)* | ~~`Features/Chart`~~ | **12건 (폐기)** | 2026-12-03 전수 폐기 ([ADR-0014](../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md)) | [**CHT 가이드 ➔**](./CHT/README.md) |
| **`WTR`** | ~~날씨 추천~~ *(폐기)* | ~~`Features/WeatherRecommendation`~~ | **11건 (폐기)** | 2026-12-03 전수 폐기 ([ADR-0014](../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md)) | [**WTR 가이드 ➔**](./WTR/README.md) |
| **총계** | | | **활성 55건 / 폐기 27건** | 아카이브 중심 · 순수 장르 그래프 2D 맵 피벗 반영 | |

---
## 2. 전체 정책 색인 (Index)

### 📌 공통 (`COM`)
- [**COM-001**](./COM/COM-001-remote-image-loading-retry.md): 원격 이미지 비동기 로딩 및 지연 재시도 (최대 3회, 1초 간격)
- [**COM-002**](./COM/COM-002-global-error-presentation-standard.md): 전역 에러 알럿 프레젠테이션 표준 (ErrorPresentable)
- [**COM-003**](./COM/COM-003-global-loading-indicator-standard.md): 전역 로딩 인디케이터 표준 규격 (LoadingPresentable)
- [**COM-004**](./COM/COM-004-spotify-token-refresh-and-fallback.md): Spotify 자격증명 토큰 자동 갱신 및 웹 Fallback
- [**COM-005**](./COM/COM-005-external-api-credential-hiding.md): 외부 API 자격증명 서버 은닉 (Spotify Secret, OpenWeatherMap/Last.fm Key)
- [**COM-006**](./COM/COM-006-external-api-timeout-and-retry.md): 외부 API 호출 타임아웃(연결 2초, 응답 3초) 및 재시도 없음 표준
- [**COM-007**](./COM/COM-007-server-spotify-token-management.md): 서버 Spotify 앱 토큰 관리 (메모리 보관, 만료 60초 전 갱신, 401 시 1회 재발급)
- [**COM-008**](./COM/COM-008-bff-api-error-response.md): BFF API 에러 응답 규격 (code·message 본문, 400/404/502/500)
- [**COM-009**](./COM/COM-009-global-audio-preview.md): 전역 음악 미리듣기 및 오디오 세션 정책 (iTunes Search API, 재생 버튼 1탭, 백그라운드 재생)

### 📌 트랙 검색 (`SRC`)
- [**SRC-001**](./SRC/SRC-001-search-input-validation.md): 검색어 입력 검증 및 공백 처리
- [**SRC-002**](./SRC/SRC-002-search-input-debounce.md): 검색어 디바운스(0.5초) 및 중복 방지
- [**SRC-003**](./SRC/SRC-003-search-pagination-limit.md): 1회 검색 페이징 크기 (20건 제한)
- [**SRC-004**](./SRC/SRC-004-infinite-scroll-trigger.md): 무한 스크롤 트리거(하단 2배 높이) 및 오프셋 계산
- [**SRC-005**](./SRC/SRC-005-search-source-fallback.md): ~~검색 소스 폴백 (Spotify → Last.fm)~~ *(폐기, ADR-0018)*
- [**SRC-006**](./SRC/SRC-006-metadata-enrichment-concurrency.md): 트랙 메타데이터 보강 동시성 제한 (최대 8개 병렬)
- [**SRC-007**](./SRC/SRC-007-lastfm-pagination-dummy-filter.md): ~~Last.fm 페이징 변환 및 더미 이미지 필터~~ *(폐기, ADR-0018)*
- [**SRC-008**](./SRC/SRC-008-ui-track-deduplication.md): UI DiffableDataSource 중복 트랙 필터링
- [**SRC-009**](./SRC/SRC-009-search-ui-texts-and-errors.md): 검색 화면 사용자 안내 및 에러 문구 규정
- [**SRC-010**](./SRC/SRC-010-silent-failure-on-loadmore.md): 무한 스크롤 추가 로드(loadMore) 실패 시 무음 처리
- [**SRC-011**](./SRC/SRC-011-search-cell-layout-prefetching.md): 검색 셀 레이아웃 규격 및 이미지 프리페칭
- [**SRC-012**](./SRC/SRC-012-track-selection-digging-routing.md): 트랙 선택 시 디깅 화면 전환 라우팅
- [**SRC-013**](./SRC/SRC-013-music-recognition.md): 음악 인식으로 곡 찾기 (검색 화면 마이크 버튼, 최대 15초, 후보에서 고르기, 인식 기록 없음)

### 📌 차트 (`CHT`)
- [**CHT-001**](./CHT/CHT-001-default-chart-segment.md): 기본 차트 세그먼트(Top Tracks) 및 탭 구성
- [**CHT-002**](./CHT/CHT-002-segment-cache-and-scroll-restore.md): 세그먼트 전환 인메모리 캐시 및 스크롤 복원
- [**CHT-003**](./CHT/CHT-003-refresh-cache-invalidation-scope.md): 새로고침 시 캐시 무효화 범위 (활성 탭 한정)
- [**CHT-004**](./CHT/CHT-004-podium-partitioning-and-threshold.md): 포디움(1~3위) 분할 및 최소 데이터 가드(최소 3개)
- [**CHT-005**](./CHT/CHT-005-mock-trend-in-production.md): 순위 변동 트렌드 데이터 생성 (임시 난수)
- [**CHT-006**](./CHT/CHT-006-first-place-artwork-crossfade.md): 1위 항목 배경 블러 크로스페이드 (0.5초)
- [**CHT-007**](./CHT/CHT-007-crossfade-and-parallax-scroll.md): 스크롤 연동 포디움/리스트 상호 크로스페이드 패럴랙스
- [**CHT-008**](./CHT/CHT-008-podium-cell-rank-differentiation.md): 포디움 셀 1위 강조 규격 (scale 1.05)
- [**CHT-009**](./CHT/CHT-009-artist-image-spotify-enrichment.md): 아티스트 이미지 Spotify 비동기 보강 (최대 8개)
- [**CHT-010**](./CHT/CHT-010-item-selection-spotify-deeplink.md): 차트 항목 탭 시 Spotify 딥링크 연동 및 웹 폴백
- [**CHT-011**](./CHT/CHT-011-chart-ui-texts-and-errors.md): 차트 사용자 안내 및 에러 문구 규정
- [**CHT-012**](./CHT/CHT-012-rank-list-cell-layout-truncation.md): 4위 이하 리스트 셀 규격 및 1줄 말줄임

### 📌 날씨 기반 추천 (`WTR`)
- [**WTR-001**](./WTR/WTR-001-location-permission-handling.md): 위치 권한 요청 및 비동기 상태 판정 (10초 타임아웃)
- [**WTR-002**](./WTR/WTR-002-location-failure-no-fallback.md): 위치 정보 실패 시 Fallback 부재
- [**WTR-003**](./WTR/WTR-003-weather-condition-and-temperature.md): OpenWeatherMap 8종 날씨 분류 및 온도 정수 표기
- [**WTR-004**](./WTR/WTR-004-weather-to-mood-tag-random-mapping.md): 날씨 상태별 무드 결정 (상태·기온·시간대 규칙 표)
- [**WTR-005**](./WTR/WTR-005-track-fetch-and-metadata-enrichment.md): BFF 단일 엔드포인트를 통한 추천 트랙 수신 (20곡 정제)
- [**WTR-006**](./WTR/WTR-006-cache-policy-and-no-auto-refresh.md): 서버 Redis 캐시(TTL 30분), GPS 격자화 및 갱신 주기
- [**WTR-007**](./WTR/WTR-007-error-handling-no-fallback-curation.md): 에러 발생 시 사용자 안내 및 대체 추천 부재
- [**WTR-008**](./WTR/WTR-008-background-gradient-and-symbol-effects.md): 날씨 상태별 배경 그라데이션 및 심볼 이펙트
- [**WTR-009**](./WTR/WTR-009-unused-ui-components-cleanup.md): 미사용 UI 컴포넌트 잔재 정리
- [**WTR-010**](./WTR/WTR-010-lastfm-track-normalization-and-identity.md): 추천 곡 식별자 규칙 (ISRC 우선 id, 정규화 키, 0곡 실패)
- [**WTR-011**](./WTR/WTR-011-spotify-metadata-enrichment.md): 곡 이미지·링크 보강 (고른 앱 기준, Spotify 첫 결과 채택, 보강 단계 3초 상한)

### 📌 보관함 (`ARC`)
- [**ARC-001**](./ARC/ARC-001-new-track-input-validation.md): 보관함 신규 트랙 필수 입력값 및 유효성 검증 (메모 500자, 이미지 5MB)
- [**ARC-002**](./ARC/ARC-002-default-metadata-values.md): 신규 트랙 기본 메타데이터 및 기본값 설정 (평점 3.0점)
- [**ARC-003**](./ARC/ARC-003-duplicate-save-and-unlimited-quota.md): 같은 기록(종류+제목+아티스트, 곡은 앨범 이름까지) 하나만 두고 다시 저장하면 기존 기록 열기, 검색 결과 하트 바로 저장, 용량 무제한
- [**ARC-004**](./ARC/ARC-004-track-edit-mode-handling.md): 트랙 수정(Edit Mode) 처리 정책
- [**ARC-005**](./ARC/ARC-005-swipe-immediate-deletion.md): 트랙 스와이프 즉시 삭제 및 낙관적 UI 업데이트
- [**ARC-006**](./ARC/ARC-006-smart-folders-classification.md): 가상 스마트 폴더 4개 분류 체계 (발매연도/청취연도/장르/별점)
- [**ARC-007**](./ARC/ARC-007-year-folder-hierarchical-drilldown.md): 연도별 폴더의 계층형 3단계 드릴다운 탐색
- [**ARC-008**](./ARC/ARC-008-main-list-sorting-and-dashboard.md): 보관함 메인 목록 정렬 (청취일 최신순) 및 대시보드 통계
- [**ARC-009**](./ARC/ARC-009-multi-genre-filter-and-condition.md): 보관함 메인 다중 조건 필터링 및 장르 교집합(AND)
- [**ARC-010**](./ARC/ARC-010-search-debounce-and-query-limits.md): 보관함 내 검색(300ms) 및 외부 검색(500ms, 20건)
- [**ARC-011**](./ARC/ARC-011-spotify-exclusive-playlist-export.md): 폴더 내보내기 방식 (Spotify 플레이리스트 · 목록 공유)
- [**ARC-012**](./ARC/ARC-012-playlist-naming-and-batch-chunks.md): 플레이리스트 생성 명명 규칙 및 100곡 청크 전송
- [**ARC-013**](./ARC/ARC-013-export-progress-cancellation-results.md): Export 진행률 UI 표시, 작업 취소 및 완료 결과 안내
- [**ARC-014**](./ARC/ARC-014-archive-system-alerts-and-texts.md): 보관함 영역 전체 시스템 얼럿 및 에러 문구 규정
- [**ARC-015**](./ARC/ARC-015-predefined-genres-metadata-scope.md): 13종 기본 추천 장르 및 곡 메타데이터 범위
- [**ARC-016**](./ARC/ARC-016-no-collision-one-touch-bookmark.md): 전역 무충돌 원터치 보관 제스처 및 시간차 온보딩 정책 (0.35s 더블탭, 좌측 스와이프)
- [**ARC-017**](./ARC/ARC-017-custom-tagging-system.md): 자유 커스텀 태그 시스템 및 스마트 폴더 연계 정책 (편집 화면 태그 입력, 필터 시트 AND, 폴더 태그 탭)
- [**ARC-018**](./ARC/ARC-018-archive-client-server-sync.md): 보관함 클라이언트-서버 동기화 (Local-First, LWW 충돌 해결, Soft Delete)
- [**ARC-019**](./ARC/ARC-019-album-track-archive-and-anchor.md): 앨범-트랙 연결 아카이빙, 홈 탭 승격 및 Cold Start 직접 심기
- [**ARC-020**](./ARC/ARC-020-editor-dismiss-confirmation.md): 기록 시트 닫기 확인 (바뀐 내용이 있으면 저장·버리기·계속 편집 확인 창)
- [**ARC-021**](./ARC/ARC-021-archive-home-display-mode.md): 아카이브 홈 보기 방식 (캐러셀·리스트·앨범 벽, 기기에 저장)
- [**ARC-022**](./ARC/ARC-022-my-checklist.md): 내 체크리스트 (설정 탭에서 관리하는 사용자 체크 항목, 필터 AND)
- [**ARC-023**](./ARC/ARC-023-listen-in-music-app.md): 기록에서 음악 앱으로 듣기 (고른 앱, ID 없으면 검색)
- [**ARC-024**](./ARC/ARC-024-top-artist-stats.md): 많이 들은 아티스트 통계 (통계 탭, 참여 아티스트별 기록 수)

### 📌 취향 지도 (`MAP`)
- [**MAP-001**](./MAP/MAP-001-2d-spatial-genre-map.md): 2D 공간 타이포그래피 장르 맵 (EverySound식 Pan & Zoom, 3단계 위계)
- [**MAP-002**](./MAP/MAP-002-subgenre-crate-listening-and-archiving.md): 장르 지도에서 세부장르 디깅 (iTunes Search, 앨범 커버 먼저, 무작위 순서, 추천 없음)

### 📌 크레이트 디깅 (`DIG`)
- [**DIG-001**](./DIG/DIG-001-seed-based-recursive-digging.md): ~~시드 트랙 기반 연쇄 유사 음악 탐색~~ (폐기 2026-12-25)
- [**DIG-002**](./DIG/DIG-002-digging-ui-texts-and-errors.md): ~~디깅 화면 안내 및 에러 문구 규정~~ (폐기 2026-12-25)
- [**DIG-003**](./DIG/DIG-003-clue-digging-flow.md): 기록한 곡·앨범에서 시작하는 단서 디깅 (크레딧·다른 앨범·샘플 원곡, 무작위 순서, 수록곡 펼치기, 추천 목록 없음)
- [**DIG-004**](./DIG/DIG-004-crate.md): 크레이트 (디깅 후보 칸, 하나만, 곡 수 제한·자동 삭제 없음)
- [**DIG-005**](./DIG/DIG-005-discovery-path.md): 발견 경로 (바로 전 출발점과 단서 하나만 저장)
- [**DIG-006**](./DIG/DIG-006-release-linking.md): 기록과 외부 발매 연결 (디깅을 처음 시작할 때, 하나면 자동·여러 개면 선택)
- [**DIG-007**](./DIG/DIG-007-sample-source-input.md): 샘플 원곡 입력 (기록 시트, 직접 입력만)

### 📌 추천 엔진 (`REC`)
- [**REC-001**](./REC/REC-001-recommendation-engine.md): 자체 음악 추천 엔진 (백엔드 내장, 곡 메타데이터, 장르·무드 코사인, Novelty 감쇄, 폴백 없음)

### 📌 설정 (`SET`)
- [**SET-001**](./SET/SET-001-spotify-account-connection.md): Spotify 계정 연동 및 연동 해제 동작
- [**SET-002**](./SET/SET-002-music-app-selection.md): 곡을 열 음악 앱 선택
- [**SET-003**](./SET/SET-003-appearance-mode.md): 화면 모드(라이트·다크)

---

## 3. 부속 문서
- [아키텍처 결정 기록 (ADR)](../adr/README.md): 아키텍처 및 핵심 기술 결정 인덱스 (ADR-0001 ~ 0006)
- [ADR-0002](../adr/ADR-0002-ports-and-adapters-multi-module.md): 포트-어댑터 구조 및 Gradle 멀티모듈 채택 (추천 소스 교체 대비)
- [미해결 과제 및 검토 안건](./open-questions.md) (`open-questions.md`)
- [정책 변경 이력](./CHANGELOG.md) (`CHANGELOG.md`)
