# 📊 CHT (Chart - 음원 차트) 정책 가이드 (폐기)

> [!WARNING]
> **도메인 전체 폐기 (2026-12-03)**: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 기능이 제거되어 `CHT-001`~`CHT-012` 전수 폐기되었습니다. ([ADR-0014](../../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md))

MusicSearch의 글로벌 인기 음원 및 아티스트 차트, 시상대(Podium) 레이아웃, 패럴랙스 스크롤 애니메이션, 인메모리 캐싱 및 Spotify 딥링크 정책입니다.

---

## 1. 차트 핵심 사용자 흐름

```mermaid
flowchart TD
    subgraph 탭선택및캐시["1. 탭 선택 및 캐시"]
        A[차트 진입] --> B[기본 'Top Tracks' 선택<br/>CHT-001]
        B --> C{인메모리 캐시 존재?<br/>CHT-002}
        C -- Yes --> D[즉시 화면 복원]
        C -- No --> E[Last.fm 차트 API 호출]
        E --> F[아티스트 Spotify 이미지 보강<br/>CHT-009]
    end

    subgraph 시상대및목록["2. 시상대(Podium) 분할"]
        F & D --> G{데이터 수 ≥ 3개?<br/>CHT-004}
        G -- No --> H[빈 화면 처리]
        G -- Yes --> I[1~3위 시상대 배치<br/>2위(좌), 1위(중앙), 3위(우) CHT-008]
        I --> J[1위 아트워크 배경 블러 크로스페이드<br/>CHT-006]
        I --> K[4위 이하 리스트 배치<br/>CHT-012]
    end

    subgraph 인터랙션["3. 스크롤 & 딥링크"]
        K --> L[스크롤 패럴랙스: 포디움 Fade-Out, 리스트 Fade-In<br/>CHT-007]
        K --> M[트랙/아티스트 탭] --> N[Spotify 앱 딥링크 / 웹 폴백<br/>CHT-010]
        K --> O[당겨서 새로고침] --> P[현재 탭 캐시만 무효화<br/>CHT-003]
    end
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **CHT-001** | 기본 세그먼트/탭 | 기본값 'Top Tracks', 상단 고정 2개 탭 (38pt 높이), SF 아이콘 제공 | 탭 전환 시 인디케이터 부드러운 이동 | [상세보기](./CHT-001-default-chart-segment.md) |
| **CHT-002** | 인메모리 캐시/스크롤 | `cachedSectionsByType` 인메모리 보존, 탭별 스크롤 오프셋 자동 복원 | 지연 없는 탭 전환 | [상세보기](./CHT-002-segment-cache-and-scroll-restore.md) |
| **CHT-003** | 새로고침 캐시 무효화 | 당겨서 새로고침 시 활성 탭 캐시만 제거 (`nil`), 비활성 탭 보존 | 백그라운드 탭 데이터 유지 | [상세보기](./CHT-003-refresh-cache-invalidation-scope.md) |
| **CHT-004** | 포디움 분할 및 가드 | 데이터 ≥ 3개 가드, 1~3위는 포디움 [2위, 1위, 3위] 배치, 4위~ 리스트 | 3개 미만 시 공백 처리 | [상세보기](./CHT-004-podium-partitioning-and-threshold.md) |
| **CHT-005** | 순위 변동 트렌드 | 1위 보합('-'), 2위 이하는 -5~+5 정수 난수 표기 | `▲ N`, `▼ N`, `-` 표시 | [상세보기](./CHT-005-mock-trend-in-production.md) |
| **CHT-006** | 1위 배경 블러 | 1위 커버를 배경에 `.systemUltraThinMaterialDark` 0.5초 크로스페이드 | 몽환적인 몰입형 배경 연출 | [상세보기](./CHT-006-first-place-artwork-crossfade.md) |
| **CHT-007** | 패럴랙스 스크롤 | 스크롤 시 포디움 Fade-Out (1→0), 리스트 Fade-In (0→1) | 스크롤에 맞춘 유기적 애니메이션 | [상세보기](./CHT-007-crossfade-and-parallax-scroll.md) |
| **CHT-008** | 포디움 1위 강조 | 1위: 배율 1.05, 위로 돌출(-14pt), 54pt 폰트 / 2·3위: 배율 0.85, 42pt | 입체적인 시상대 형태 구현 | [상세보기](./CHT-008-podium-cell-rank-differentiation.md) |
| **CHT-009** | 아티스트 이미지 보강 | Last.fm 미제공 아티스트 사진을 Spotify 병렬(최대 8개) 검색으로 주입 | 최고화질 원본 자동 채택 | [상세보기](./CHT-009-artist-image-spotify-enrichment.md) |
| **CHT-010** | Spotify 딥링크 연동 | 아이템 탭 시 Spotify 앱 딥링크 우선 호출, 실패 시 웹 검색 폴백 (날씨·디깅은 SET-002 고른 앱 기준) | Spotify 즉시 재생 및 탐색 | [상세보기](./CHT-010-item-selection-spotify-deeplink.md) |
| **CHT-011** | 차트 UI 문구 표준 | 'Chart', '지금 가장 뜨거운 트랙과 아티스트', 실패 시 '재시도' 알럿 | 표준 UI 텍스트 일관 유지 | [상세보기](./CHT-011-chart-ui-texts-and-errors.md) |
| **CHT-012** | 4위 이하 리스트 셀 | 썸네일 40x40pt(r8), 순위 30pt, 제목/가수 1줄 말줄임(.byTruncatingTail) | 정돈된 1줄 행 레이아웃 | [상세보기](./CHT-012-rank-list-cell-layout-truncation.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-CHT-001] 새로고침 시 타 세그먼트 캐시 유지 검토** ([CHT-003](./CHT-003-refresh-cache-invalidation-scope.md) 관련): 전체 차트 데이터 동기화를 위해 당겨서 새로고침 시 모든 탭 캐시를 함께 무효화할지 결정 필요.
* ⚠️ **[OQ-CHT-002] 차트 아이템 3개 미만 시 화면 공백** ([CHT-004](./CHT-004-podium-partitioning-and-threshold.md) 관련): 1~2개 곡만 응답되었을 때 화면 전체가 공백이 되는 현상 방지를 위한 Fallback UI 필요.
* ⚠️ **[OQ-CHT-003] 프로덕션 코드의 순위 변동 난수 생성** ([CHT-005](./CHT-005-mock-trend-in-production.md) 관련): Mock 난수(`Int.random`) 제거 및 고정값("-") 전환 여부 정비 필요.
