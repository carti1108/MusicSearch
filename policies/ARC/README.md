# ARC (Archive - 보관함) 정책 목록

보관함 트랙 추가·수정·삭제, SwiftData 저장, 스마트 폴더 4종, 필터링 및 Spotify 플레이리스트 내보내기 관련 정책입니다.

| 정책 번호 | 상태 | 정책 제목 | 주요 근거 |
| :--- | :---: | :--- | :--- |
| **[ARC-001](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-001-new-track-input-validation.md)** | 확정 | 보관함 신규 트랙 필수 입력값 및 유효성 검증 | `MusicSearch/Features/Archive/AddArchive/Sources/TCA/Views/AddArchiveView.swift:50-51` |
| **[ARC-002](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-002-default-metadata-values.md)** | 확정 | 신규 트랙 기본 메타데이터 및 기본값 설정 | `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:34-43` |
| **[ARC-003](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-003-duplicate-save-and-unlimited-quota.md)** | 확정 | 트랙 중복 저장 허용 및 보관함 총 용량 무제한 | `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:233-260` |
| **[ARC-004](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-004-track-edit-mode-handling.md)** | 확정 | 트랙 수정(Edit Mode) 처리 정책 | `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:55-80, 252-260` |
| **[ARC-005](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-005-swipe-immediate-deletion.md)** | 확정 | 트랙 스와이프 즉시 삭제 및 낙관적 UI 업데이트 | `MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/Views/ArchiveView.swift:112-118` |
| **[ARC-006](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-006-smart-folders-classification.md)** | 확정 | 가상 스마트 폴더 4개 분류 체계 | `MusicSearch/Features/Archive/ArchiveFolder/Sources/TCA/ArchiveFolderFeature.swift:60-106` |
| **[ARC-007](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-007-year-folder-hierarchical-drilldown.md)** | 확정 | 연도별 폴더의 계층형 3단계 드릴다운 탐색 | `MusicSearch/Features/Archive/Shared/Data/Sources/ArchiveRepositoryImpl.swift:29-123` |
| **[ARC-008](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-008-main-list-sorting-and-dashboard.md)** | 확정 | 보관함 메인 목록 정렬 및 실시간 대시보드 통계 | `MusicSearch/Features/Archive/Shared/Data/Sources/ArchiveRepositoryImpl.swift:15-19` |
| **[ARC-009](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-009-multi-genre-filter-and-condition.md)** | 확정 | 보관함 메인 다중 조건 필터링 및 장르 교집합(AND) | `MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/Views/ArchiveView.swift:20-29` |
| **[ARC-010](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-010-search-debounce-and-query-limits.md)** | 확정 | 보관함 내 검색 및 외부 음원 메타데이터 검색 디바운스 | `MusicSearch/Features/Archive/ArchiveSearch/Sources/TCA/ArchiveSearchFeature.swift:59-70` |
| **[ARC-011](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-011-spotify-exclusive-playlist-export.md)** | 확정 | Spotify 단독 연동 및 인증 전제조건 | `MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/ArchiveFolderDetailFeature.swift:107-142` |
| **[ARC-012](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-012-playlist-naming-and-batch-chunks.md)** | 확정 | 플레이리스트 생성 명명 규칙 및 100곡 청크 전송 | `MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/ArchiveFolderDetailFeature.swift:122-124` |
| **[ARC-013](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-013-export-progress-cancellation-results.md)** | 확정 | Export 진행률 UI 표시, 작업 취소 및 완료 결과 안내 | `MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/Views/ArchiveFolderDetailView.swift:55-74` |
| **[ARC-014](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-014-archive-system-alerts-and-texts.md)** | 확정 | 보관함 영역 전체 시스템 얼럿 및 에러 문구 규정 | `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:220-230` |
| **[ARC-015](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/ARC/ARC-015-predefined-genres-metadata-scope.md)** | 확정 | 13종 기본 추천 장르 및 곡 메타데이터 범위 | `MusicSearch/Features/Archive/Shared/Domain/Sources/PredefinedGenre.swift:10-44` |
