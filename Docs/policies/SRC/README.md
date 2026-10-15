# SRC (TrackSearch - 음악 검색) 정책 목록

음악 검색 화면의 입력 유효성, 디바운스, 페이징, 외부 API 연동 및 메타데이터 보강 관련 정책입니다.

| 정책 번호 | 상태 | 정책 제목 | 주요 근거 |
| :--- | :---: | :--- | :--- |
| **[SRC-001](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-001-search-input-validation.md)** | 확정 | 검색어 입력 검증 및 공백 처리 | `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:92-109` |
| **[SRC-002](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-002-search-input-debounce.md)** | 확정 | 검색어 디바운스 및 중복 방지 | `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:46, 51, 82-90` |
| **[SRC-003](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-003-search-pagination-limit.md)** | 확정 | 1회 검색 페이징 크기 | `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:45, 123, 170` |
| **[SRC-004](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-004-infinite-scroll-trigger.md)** | 확정 | 무한 스크롤 트리거 및 오프셋 계산 | `MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackSearchViewController.swift:227-235` |
| **[SRC-005](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-005-search-source-fallback.md)** | 확정 | 검색 소스 폴백 (Spotify → Last.fm) | `MusicSearch/Features/TrackSearch/Shared/Domain/Sources/SearchTracksUseCaseImpl.swift:45-63` |
| **[SRC-006](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-006-metadata-enrichment-concurrency.md)** | 확정 | 트랙 메타데이터 보강 동시성 제한 | `MusicSearch/Features/TrackSearch/Shared/Domain/Sources/EnrichTracksUseCaseImpl.swift:19, 24, 31-75` |
| **[SRC-007](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-007-lastfm-pagination-dummy-filter.md)** | 확정 | Last.fm 페이징 변환 및 더미 이미지 필터 | `MusicSearch/Features/TrackSearch/Shared/Data/Sources/TrackRepositoryImpl.swift:29, 74-76, 93-107` |
| **[SRC-008](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-008-ui-track-deduplication.md)** | 확정 | UI DiffableDataSource 중복 트랙 필터링 | `MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackSearchViewController.swift:128-130` |
| **[SRC-009](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-009-search-ui-texts-and-errors.md)** | 확정 | 검색 화면 사용자 안내 및 에러 문구 규정 | `MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackSearchViewController.swift:35, 67, 93, 133-161` |
| **[SRC-010](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-010-silent-failure-on-loadmore.md)** | 확정 | 무한 스크롤 추가 로드(loadMore) 실패 시 무음 처리 | `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:195-199` |
| **[SRC-011](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-011-search-cell-layout-prefetching.md)** | 확정 | 검색 셀 레이아웃 규격 및 이미지 프리페칭 | `MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackListCell.swift:17-92` |
| **[SRC-012](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/SRC/SRC-012-track-selection-digging-routing.md)** | 확정 | 트랙 선택 시 디깅 화면 전환 라우팅 | `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:70-72` |
