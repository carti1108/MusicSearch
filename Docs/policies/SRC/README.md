# 🔍 SRC (TrackSearch - 트랙 검색) 정책 가이드

MusicSearch의 통합 검색, Spotify/Last.fm 2단계 폴백, 메타데이터 동시성 제어, 무한 스크롤 및 MusicDigging 라우팅 정책입니다.

---

## 1. 트랙 검색 핵심 사용자 흐름

```mermaid
flowchart TD
    subgraph 검색입력["1. 검색어 입력 및 검증"]
        A[사용자 타이핑] --> B{0.5초 디바운스<br/>SRC-002}
        B --> C{공백 제거 후 빈 문자열?<br/>SRC-001}
        C -- Yes --> D[화면 초기화 및 검색 대기]
        C -- No --> E[1차 Spotify 검색 시도<br/>SRC-003]
    end

    subgraph 검색및폴백["2. 다중 소스 검색 & 폴백"]
        E --> F{성공 & 결과 > 0?<br/>SRC-005}
        F -- Yes --> G[Spotify 결과 채택]
        F -- No 또는 에러 --> H[2차 Last.fm 폴백 검색<br/>SRC-007]
        G & H --> I[최대 8개 병렬 메타데이터 보강<br/>SRC-006]
    end

    subgraph 결과렌더링["3. 목록 렌더링 & 인터랙션"]
        I --> J[중복 트랙 필터링<br/>SRC-008]
        J --> K[카드 셀 렌더링 & 이미지 프리페칭<br/>SRC-011]
        K --> L{스크롤 하단 2배 도달?<br/>SRC-004}
        L -- Yes --> M[다음 20곡 추가 로드<br/>실패 시 무음 처리 SRC-010]
        K --> N[트랙 탭] --> O[MusicDigging 화면 푸시 라우팅<br/>SRC-012]
    end
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **SRC-001** | 검색어 검증/공백 | 공백/개행 정규화, 빈 문자열 시 진행 Task 취소 및 화면 리셋 | 대기 상태로 복귀 | [상세보기](./SRC-001-search-input-validation.md) |
| **SRC-002** | 디바운스/중복방지 | 0.5초 디바운스, 직전 동일 검색어 필터링 (`removeDuplicates`) | 타이핑 멈춤 시 자동 검색 | [상세보기](./SRC-002-search-input-debounce.md) |
| **SRC-003** | 1회 페이징 크기 | 1회 검색당 20건 제한 (`limit: 20`, `offset: 0`) | 20건씩 순차 로드 | [상세보기](./SRC-003-search-pagination-limit.md) |
| **SRC-004** | 무한 스크롤 트리거 | 하단 뷰포트 2배 지점에서 선제 호출, 오프셋 +20 누적 | 끊김 없는 연속 스크롤 | [상세보기](./SRC-004-infinite-scroll-trigger.md) |
| **SRC-005** | 검색 소스 폴백 | 1차 Spotify 호출 → 실패 또는 0건 시 2차 Last.fm 자동 폴백 | 통합 검색 결과 제공 | [상세보기](./SRC-005-search-source-fallback.md) |
| **SRC-006** | 메타데이터 동시성 | 고화질 앨범아트 보강 시 최대 동시 요청 8개 제한 (TaskGroup) | 상위 8개씩 순차 보강 | [상세보기](./SRC-006-metadata-enrichment-concurrency.md) |
| **SRC-007** | Last.fm 변환/더미필터 | `page = (offset/limit) + 1`, 기본 별모양 더미 해시 제외, HTTPS 강제 | 깨끗한 앨범아트 노출 | [상세보기](./SRC-007-lastfm-pagination-dummy-filter.md) |
| **SRC-008** | Diffable 중복 방지 | `seen` Set을 통한 고유 트랙 사전 필터링 | UI 충돌 및 크래시 방지 | [상세보기](./SRC-008-ui-track-deduplication.md) |
| **SRC-009** | UI 안내 문구 표준 | '검색', '아티스트, 곡 제목 검색', '검색 결과가 없습니다.' 등 | 표준 UI 문구 일관 제공 | [상세보기](./SRC-009-search-ui-texts-and-errors.md) |
| **SRC-010** | 추가 로드 무음 처리 | 스크롤 중 추가 페이징(loadMore) 실패 시 알럿 없이 로깅 후 종료 | 팝업 방해 없이 탐색 지속 | [상세보기](./SRC-010-silent-failure-on-loadmore.md) |
| **SRC-011** | 셀 규격 및 프리페칭 | DSTrackRow regular, 최소 높이 88pt, 앨범아트 56x56pt(r8), 화면 밖 선제 캐싱 | 스크롤 끊김 및 깜빡임 방지 | [상세보기](./SRC-011-search-cell-layout-prefetching.md) |
| **SRC-012** | 디깅 화면 라우팅 | 트랙 탭 시 씨앗 곡 주입하여 MusicDigging Child RIB 푸시 | 뒤로가기 시 Child RIB 해제 | [상세보기](./SRC-012-track-selection-digging-routing.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-SRC-001] 검색 디바운스 시간 검토** ([SRC-002](./SRC-002-search-input-debounce.md) 관련): 모바일 표준 0.3초 대비 현재 0.5초 반응 지연 체감 완화를 위한 단축 검토.
* ⚠️ **[OQ-SRC-002] 검색 결과 0건 시 Last.fm 폴백 의도** ([SRC-005](./SRC-005-search-source-fallback.md) 관련): Spotify 호출 에러뿐만 아니라 '정상 0건'일 때도 폴백하는 것이 기획 의도에 맞는지 확인 필요.
* ⚠️ **[OQ-SRC-003] DiffableDataSource 중복 트랙 표시 버그** ([SRC-008](./SRC-008-ui-track-deduplication.md) 관련): Last.fm 매핑 시 UUID 임의 발급으로 중복 필터가 우회되는 현상 정비 필요.
* ⚠️ **[OQ-SRC-004] 무한 스크롤 실패 시 무음 처리** ([SRC-010](./SRC-010-silent-failure-on-loadmore.md) 관련): 추가 로드 실패 시 재시도 토스트나 인디케이터 추가 검토.
