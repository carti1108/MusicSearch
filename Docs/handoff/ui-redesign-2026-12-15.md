# 🤝 Session Handoff: MusicSearch UI 리디자인 (클린룸 팔레트·손맛·폼 마감)
- **작성 시각 / 브랜치 / 최신 커밋**: `2026-12-15 16:30` / `docs/ui-redesign-handoff` / `49659a0` (`origin/main` 기준 분기)

## 1. 최종 목표 (Goal)
- `MusicSearch` iOS 앱의 UI 시각 톤을 **단일 클린룸(Clean-Room Lab) 팔레트 + 단일 포인트 색(Visor Bronze)**으로 통일하고, **모바일 손맛(햅틱·전환 폴리싱)**과 **에디터·아카이브·검색 화면 마감**을 마무리한다.
- **참고 와이어프레임 (인터랙티브 HTML)**: `Docs/design-system/wireframes/clean-room-ui-v4.html`
- **관련 기존 ADR 포인터**:
  - `Docs/adr/ADR-0008-figma-ssot-and-token-codegen.md` (토큰 코드젠 구조 확인 필요)
  - `Docs/adr/ADR-0020-mono-palette-and-light-variables.md` (현 모노 팔레트 결정 근거 — 변경 시 대체/갱신 검토)
  - `Docs/adr/ADR-0024-genre-map-full-dot-graph.md` (장르맵 렌더링 정책)

## 2. 완료된 작업 (Completed)
- `main` 최신화(`49659a0`) 및 `Core/DesignSystem` · `Screens` 전체 UI 코드 감사 완료.
- `Docs/design-system/wireframes/clean-room-ui-v4.html` — 4개 핵심 화면(`Archive`, `GenreMap`, `ArchiveEditor`, `Search`)의 Light(Clean-Room)/Dark(Studio) 통합 와이어프레임 보드 작성 완료.
- 새 브랜치 `docs/ui-redesign-handoff` 생성 및 핸드오프 문서 커밋·푸시 (macOS 이어받기용).

## 3. 현재 진행 중 & 남은 작업 (In Progress & Next Steps)
macOS 환경에서 아래 순서대로 구현하고 Xcode 시뮬레이터(접근성 트리 + 필요 시 스크린샷)로 검증한다.

1. **디자인 토큰 통합 및 레거시 정리 (1순위 — 톤 통일)**
   - `MusicSearch/Core/DesignSystem/Sources/Tokens/Generated/DesignTokens.swift:L7-L154` (주의: 코드젠 원본/스크립트 존재 여부를 `ADR-0008` 기준으로 먼저 확인)
     - 클린룸 5색 팔레트 반영:
       - Light: `backgroundBase` `#EEF3F0`, `surfaceBase` `#E3E8E5`, `surfaceRaised` `#F7FAF8`, `textPrimary` `#0D0F12`, `textSecondary` `#6E7571`, `borderDefault` `#989D9A`, **신규 단일 포인트 `accentWarm`/`visorBronze`**: Light `#8C7A66` / Dark `#C1B3A2`
       - Dark: `backgroundBase` `#0D0F12`, `surfaceBase` `#15191D`, `surfaceRaised` `#1D2227`, `textPrimary` `#EEF3F0`
     - 삭제된 날씨·차트 레거시 토큰(`weather*`, `trend*`, `brandSpotify` 미사용 여부) 정리 검토.
   - `MusicSearch/Screens/Sources/GenreMap/GenreMapPalette.swift:L15-L58` 및 `GenreMapDrawing.swift:L204-L259`
     - 다크모드 전용 라벤더(`#EEEEFF` / `#B4B4F0` / `#8C8CB8`) 제거 → 앱 공통 카본 + Visor Bronze 할로/라인/선택 링으로 통일해 `GenreMapSheetView`와 시각 세계관 일치.
   - `MusicSearch/Screens/Sources/Hosting/HostedScreen.swift:L109`
     - `view.backgroundColor = .systemBackground` → `DSColor.backgroundBase.uiColor`로 교체(라이트 모드 전환 플래시 제거).
   - `MusicSearch/Screens/Sources/GenreMap/GenreMapCanvas.swift:L81-L86`
     - `traitCollection` 변경(다크/라이트 전환·Dynamic Type 변경) 시 `GenreMapScene` 무효화/재생성 보강.

2. **햅틱 피드백 계층 추가 (2순위 — 모바일 손맛)**
   - 현재 코드베이스 전체에 `UIFeedbackGenerator` / `.sensoryFeedback` 0건.
   - 5개 핵심 접점에 절제된 햅틱 연결:
     - `DSStarRating` (0.5점 단위 드래그/탭 → `.selectionChanged`)
     - `CoverCarousel` 센터 아이템 스냅 (`ArchiveCarouselScreen.swift`) → `.selectionChanged`
     - `GenreMapCanvas` 노드 선택 → `.impact(.light)`
     - `SearchScreenView` 하트 저장 토글 → `.impact(.medium)`
     - `ArchiveEditorScreenView` 저장 성공 / 삭제 → `.notification(.success / .warning)`

3. **화면별 UI 마감 및 미사용 자산 연결 (3순위)**
   - `MusicSearch/Screens/Sources/Archive/ArchiveScreenView.swift:L28-L66`
     - 상단 `ScreenHeader` 버튼 4개 과밀 정리(보기모드·필터 통합 검토), 2카드 대시보드를 1줄 헤어라인 수치 바로 슬림화, `state.items.isEmpty`일 때 빈 `Spacer()` 대신 `DSEmptyState` + 첫 기록 유도 CTA 연결.
   - `MusicSearch/Screens/Sources/Archive/ArchiveCarouselScreen.swift:L53-L65`
     - `.animation(nil, value: item.id)` 제거하고 부드러운 크로스페이드 적용.
   - `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift:L91-L256`
     - 상단에 앨범 아트워크 프리뷰 헤더 추가, 날것 `TextField`(`title`, `artist`, 장르/태그 입력)를 `surfaceRaised` 입력 박스로 통일.
     - `FlowChips`(`L239-L256`)를 가로 `ScrollView`에서 진짜 줄바꿈 `Layout`(Wrapping Flow)으로 교체하고 `ArchiveFilterSheet`와 칩 레이아웃 통일.
     - `.scrollDismissesKeyboard(.interactively)` 추가.
   - `MusicSearch/Screens/Sources/Search/SearchScreenView.swift:L12-L43`
     - `UINavigationController` 내부 중복 `NavigationStack` 제거, 하트 저장 시 미사용 상태인 `DesignSystem`의 `DSToast` 연결.

4. **후속 검증 게이트 (macOS)**
   - Tuist 생성 및 빌드·단위 테스트 실행 (`tuist generate` / `xcodebuild test` — 좁은 범위 테스트 우선, 마지막에 전체 스위트).
   - iOS 시뮬레이터에서 Light/Dark 모드 전환, Dynamic Type, `Archive`·`GenreMap`·`ArchiveEditor`·`Search` 4개 화면 접근성 트리 및 시각 확인.
   - `ADR-0020` 팔레트 변경이 확정되면 `docs:adr-manager`로 후속 ADR 기록 여부 결정.

## 4. 핵심 결정 및 막혔던 경로 (Key Decisions & Dead Ends)
- **확정된 결정**:
  - **시각 방향**: 스위스 유틸리티 미니멀 + 정밀 하드웨어(클린룸) 톤. 카드·그림자 남발 대신 `1px` 헤어라인, 여백, 고정폭 숫자, **단일 포인트 색(Visor Bronze `#C1B3A2` / `#8C7A66`)**으로 전 화면 통일.
  - **지켜야 할 시그니처**: `GenreMap` 커스텀 CoreGraphics 캔버스(LOD + 반열림 시트)와 `Archive` 3D 커버플로우 + 블러 배경은 핵심 정체성이므로 유지하면서 마감만 끌어올린다.
- **재시도 금지 / 제약 (Dead Ends)**:
  - **Windows 환경 제약**: 현재 핸드오프는 Windows에서 작성되어 `tuist` / `xcodebuild` / iOS 시뮬레이터 검증을 수행하지 않았음. 모든 코드 변경과 빌드·UI 검증은 macOS에서 진행할 것.
  - **`.agents/handoff-latest.md`는 `.gitignore` 대상**: `.agents/*`가 gitignore되어 있으므로, 기기 간 이동이 필요한 핸드오프 문서는 반드시 `Docs/handoff/`처럼 추적되는 경로에 둘 것.
  - **장르맵 라벤더 톤 재사용 금지**: 다크모드 장르맵에만 별도 라벤더 팔레트를 두는 방식은 시트/탭바와 톤이 분열되므로 채택하지 않음.

## 5. 워킹 트리 및 테스트 상태
- **브랜치**: `docs/ui-redesign-handoff` (`origin/main` `49659a0` 기반)
- **추가 파일**:
  - `Docs/handoff/ui-redesign-2026-12-15.md`
  - `Docs/design-system/wireframes/clean-room-ui-v4.html`
- **미추적 로컬 파일**: `.idea/` (커밋 제외)
- **테스트 상태**: 문서·와이어프레임만 추가했으며, Windows 환경이므로 Xcode 빌드/테스트 미실행.
