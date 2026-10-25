# 인수인계: 디자인 시스템 화면 이전 (Windows → Mac)

- 계획: [2026-10-24-design-system-migration.md](./2026-10-24-design-system-migration.md) — Global Constraints 필독
- 브랜치: `refactor/ds-migration` (main 기준, PR은 Task 9 뒤에 하나)
- 실행: superpowers:executing-plans (인라인), 마지막에 브랜치 전체 리뷰

## 절대 규칙

**빌드·테스트·시뮬레이터 실행은 사용자가 직접 한다.** 에이전트는 `tuist build`/`test`/`run`, `xcodebuild`, `swift build`/`test`를 실행하지 않는다. 검증 단계마다 명령과 기대 결과를 제시하고 멈춘 뒤, 사용자가 붙여 준 결과로 판단한다 (실패 확인·화면 확인 포함). `tuist generate`와 `Tools/design-tokens`의 npm 명령은 실행해도 된다.

확인 범위는 기능별 테스트 스킴(`tuist test Chart` 등)과 기능 Example 앱(`FeatureChartExample` 등). 전체 앱 빌드(`tuist build MusicSearch`)는 Task 1 검증과 Task 9에서만.

## 상태

| Task | 상태 | 커밋 |
|---|---|---|
| 1 공통 (탭 바·로딩·오류 문구) | 작성 완료, **미검증** | `574aead` |
| 2 차트 | 작성 완료, **미검증** | `23a4618` |
| 3 트랙 검색 ~ 9 정리 | 미착수 | — |

Task 1~2는 Windows에서 Swift 컴파일러 없이 작성했다. 컴파일 오류가 있을 수 있다.

## 다음 할 일

1. **Task 1~2 검증** — 사용자에게 아래를 요청하고 결과를 받는다.
   ```bash
   tuist generate
   tuist test Chart
   tuist build MusicSearch
   ```
   시뮬레이터(`FeatureChartExample`, 앱 차트 탭): 초기 화면 포디움 가운데, 스크롤 시 4위부터 행, 빠른 스크롤에서 아트 섞임 없음, 접근성 글자 크기에서 순위 숫자 잘림 없음, 탭 바 선택색 #7DDEF5. 오류가 나오면 고치고 같은 확인을 반복한다.
2. **Task 3~9** — 계획 순서대로. 각 Task 끝에서 해당 기능 스킴 테스트와 Example 앱 확인을 사용자에게 요청한다.
3. **마무리** — 브랜치 전체 리뷰 → PR 하나 (기능별 이전 전후 스크린샷 포함).

## 이미 내린 결정 (Task 1~2)

- **로딩 표시**: `LoadingPresentable`은 시스템 스피너(`UIActivityIndicatorView`)를 유지하고 색(`textSecondary`)·VoiceOver 라벨(`DSLoadingIndicator.accessibilityLabel`)만 토큰으로. 공개 API가 `UIActivityIndicatorView`를 노출해 차트·디깅·검색 화면이 의존하기 때문. `MSUtil` → `MSDesignSystem` 의존 추가.
- **차트 큰 제목**: 30pt Heavy → Figma 확정안 `DSTypography.headlineMd`(24pt Semibold).
- **아티스트 포디움**: 기존 `isArtist` 분기를 없애고 트랙과 같은 `DSPodiumCard`로.
- **차트 배경**: `DSBlurredBackdrop(.artwork(1위 아트))`를 자식 `UIHostingController`로, 1위가 바뀌면 0.5초 크로스페이드로 `rootView` 교체. Kingfisher `ImagePrefetcher`는 유지.
- **세그먼트**: `applyDSStyle()` + 기존 SF Symbol 이미지, 접근성 라벨 "차트 종류".
- 셀은 `UIHostingConfiguration`. 포디움의 1위 확대·높이 조정은 `DSPodiumPlace.layoutScale`·`verticalOffset`을 셀에서 `scaleEffect`·`offset`으로 적용. 기존 스크롤 크로스페이드(`contentView` alpha·transform)는 그대로.

## 남은 계획상 결정 (사용자 확인 완료)

- 장르 없는 보관 곡은 칩에 "기타" (Task 6).
- 트랙 검색의 `UISearchController`를 `DSSearchField` + 닫기 버튼으로 교체, 검색 로직은 인터랙터 그대로 (Task 3).
- 행의 재생 중·보관됨 상태는 연결 지점만 두고 이슈 #4·#5에서 연결.
