# CHT (Chart - 차트) 정책 목록

탑 트랙 및 탑 아티스트 차트 조회, 포디움 분할 레이아웃, 트렌드, 세그먼트 전환 및 딥링크 관련 정책입니다.

| 정책 번호 | 상태 | 정책 제목 | 주요 근거 |
| :--- | :---: | :--- | :--- |
| **[CHT-001](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-001-default-chart-segment.md)** | 확정 | 기본 차트 세그먼트 및 탭 구성 | `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:38, 64` |
| **[CHT-002](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-002-segment-cache-and-scroll-restore.md)** | 확정 | 세그먼트 전환 인메모리 캐시 및 스크롤 복원 | `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:41, 70-76` |
| **[CHT-003](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-003-refresh-cache-invalidation-scope.md)** | 확정 | 새로고침 시 캐시 무효화 범위 | `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:84-87` |
| **[CHT-004](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-004-podium-partitioning-and-threshold.md)** | 확정 | 포디움(1~3위) 분할 및 최소 데이터 가드 | `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:158-169` |
| **[CHT-005](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-005-mock-trend-in-production.md)** | 확정 | 순위 변동 트렌드 데이터 생성 | `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:181, 199` |
| **[CHT-006](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-006-first-place-artwork-crossfade.md)** | 확정 | 1위 항목 배경 블러 크로스페이드 | `MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:48, 56, 161-166, 214-217` |
| **[CHT-007](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-007-crossfade-and-parallax-scroll.md)** | 확정 | 스크롤 연동 포디움/리스트 상호 크로스페이드 | `MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:373-406` |
| **[CHT-008](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-008-podium-cell-rank-differentiation.md)** | 확정 | 포디움 셀 1위 강조 규격 | `MusicSearch/Features/Chart/Feature/Sources/Views/Cells/PodiumCell.swift:148-175` |
| **[CHT-009](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-009-artist-image-spotify-enrichment.md)** | 확정 | 아티스트 이미지 Spotify 비동기 보강 | `MusicSearch/Features/Chart/Shared/Domain/Sources/FetchChartTopArtistsUseCaseImpl.swift:28-34` |
| **[CHT-010](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-010-item-selection-spotify-deeplink.md)** | 확정 | 차트 항목 탭 시 Spotify 딥링크 연동 | `MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:89-110, 213-229` |
| **[CHT-011](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-011-chart-ui-texts-and-errors.md)** | 확정 | 차트 사용자 안내 및 에러 문구 규정 | `MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:120, 128, 202` |
| **[CHT-012](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/CHT/CHT-012-rank-list-cell-layout-truncation.md)** | 확정 | 4위 이하 리스트 셀 규격 | `MusicSearch/Features/Chart/Feature/Sources/Views/Cells/RankListCell.swift:19, 41, 73, 80, 89-120` |
