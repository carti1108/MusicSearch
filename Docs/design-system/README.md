# MusicSearch 디자인 시스템

iOS와 Android가 함께 구현하는 플랫폼 중립 디자인 시스템 명세입니다. 설계 배경은 [디자인 시스템 설계 문서](../superpowers/specs/2026-10-23-design-system-design.md)를 참고합니다.

- **Figma**: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) — 페이지 `Tokens`(변수·타입 견본), `Components`(컴포넌트 16종 + 아이콘 + 시스템 탭 바 참고), `Screens`(날씨·차트·차트 스크롤·검색·디깅·보관함). `Components`·`Screens`는 [`Tools/figma-builder`](../../Tools/figma-builder/README.md) 플러그인이 생성한다
- **상태**: 확정 (2026-10-24) · 기능 화면 이전 완료, 옛 `DesignSystem.swift` 삭제 (2026-10-25)

---

## 흐름

```mermaid
flowchart LR
    F["Figma 변수·컴포넌트<br/>(SSOT)"] -->|내보내기 + npm run import| J["tokens/tokens.json<br/>(DTCG)"]
    J -->|npm run build| S["DesignTokens.swift<br/>(iOS, 생성물 커밋)"]
    J -.->|후속: Android| K["Kotlin 토큰"]
    S --> C["SwiftUI 컴포넌트"]
```

- 기준은 Figma입니다. Figma 확정 후에는 `tokens.json`을 손으로 고치지 않고, Figma에서 내보내 `npm run import`로 반영합니다.
- 기능 코드는 `semantic` 토큰만 씁니다. `primitive`는 `semantic`이 참조하는 원시 팔레트이며 코드로 생성하지 않습니다.

## 이름 대응 규칙

| Figma 변수 (컬렉션 `semantic`) | tokens.json | Swift |
|---|---|---|
| `color/text/primary` | `semantic.color.text.primary` | `DSColor.textPrimary` (다크 값) |
| `light/color/text/primary` | `semantic.light.color.text.primary` | `DSColor.textPrimary` (라이트 값) |
| `space/md` | `semantic.space.md` | `DSSpacing.md` |
| `typography/title/md/fontSize` 외 4개 | `semantic.typography.title.md.*` | `DSTypography.titleMd` |

카테고리별 Swift 타입: `color` → `DSColor`, `space` → `DSSpacing`, `radius` → `DSRadius`, `size` → `DSSize`, `effect` → `DSEffect`, `typography` → `DSTypography`.

## 명령 (`Tools/design-tokens/`)

| 명령 | 하는 일 |
|---|---|
| `npm test` | 도구 단위 테스트 |
| `npm run validate` | 필수 토큰, 참조, 숫자 타입, 글자 대비(WCAG AA 4.5:1) 검사 |
| `npm run build` | 검증 후 `MusicSearch/Core/DesignSystem/Sources/Tokens/Generated/DesignTokens.swift` 생성 |
| `npm run check` | 생성 결과와 커밋된 파일이 다르면 실패 |
| `npm run import -- <내보내기 폴더>` | Tokens Studio 내보내기를 정규화·검증해 `tokens.json`에 반영 (검증 실패 시 파일을 바꾸지 않음) |

## Figma → 코드 반영 절차

Figma 변수를 바꾼 뒤 아래 순서로 반영합니다. 같은 Figma 상태를 다시 내보내면 `tokens.json`은 바이트 단위로 같게 나옵니다.

1. Figma에서 **Tokens Studio for Figma** 플러그인을 실행합니다 (Ctrl + / → `Tokens Studio`).
2. Settings에서 **Token Format = W3C DTCG**인지 확인합니다.
3. Tokens 탭의 기존 토큰 세트(`primitive/dark`, `semantic/dark`)를 오른쪽 클릭 → **Delete**로 지웁니다. Import는 추가·갱신만 하고 Figma에서 지운 변수를 지우지 않으므로, 지우지 않으면 삭제한 토큰이 내보내기에 남습니다.
4. Styles & Variables → **Import variables**에서 `primitive`, `semantic` 컬렉션을 가져옵니다.
5. Tools → **Export to file/folder**로 폴더째 내보냅니다 (`$metadata.json`, `primitive/dark.json`, `semantic/dark.json`이 생김).
6. `Tools/design-tokens/`에서 실행합니다.
   ```bash
   npm run import -- <내보낸 폴더>
   npm run build
   npm run check
   ```
7. `tokens.json`과 `DesignTokens.swift`의 변경을 함께 커밋합니다.

가져오기가 하는 일: 컬렉션 이름을 참조에 붙이기(`{color.gray.0}` → `{primitive.color.gray.0}`), 색을 대문자 hex로(불투명이면 6자리), 숫자를 소수 셋째 자리로, `fontWeights`·`text` 타입을 `number`·`fontFamily`로, Figma 전용 `$extensions` 제거, 키 정렬.

Figma MCP 커넥터로 내보내지 않는 이유는 [ADR-0008](../adr/ADR-0008-figma-ssot-and-token-codegen.md)을 참고합니다.

## Figma 파일 메모

- 변수 컬렉션: `primitive`(원시 팔레트, 스코프 숨김), `semantic`(기능이 쓰는 토큰). 각각 모드 1개 `dark`. 다크 `semantic` 색 변수에 iOS 코드 문법(`DSColor.textPrimary` 등)이 설정되어 있습니다.
- 라이트 모드: Starter 요금제는 컬렉션마다 모드가 1개라, 라이트 값은 같은 `semantic` 컬렉션의 `light/color/...` 변수로 둡니다. 다크 `color/...`와 이름이 같고 접두어만 다릅니다. 생성기는 둘을 짝지어 `DSColorToken(dark:light:)`를 만들고, 한쪽이 없으면 실패합니다. 글자 대비 검사는 두 모드 모두에 적용됩니다.
- 색 값의 기준은 [`Tools/figma-builder`](../../Tools/figma-builder/README.md)의 색 표(`SEMANTIC_COLORS`)입니다. 플러그인이 실행할 때마다 다크·라이트 변수 값을 그 표대로 덮어씁니다.
- 텍스트 스타일 9개는 `typography/*` 변수(크기·행간·자간·굵기)에 바인딩되어 있습니다.
- **폰트 대체**: SF Pro·SF Mono는 공유 Figma 파일에서 렌더링되지 않아 미리보기는 Inter·Roboto Mono로 그립니다. 토큰의 `fontFamily` 값(`SF Pro`, `SF Mono`)은 iOS 시스템 폰트를 뜻하며 텍스트 스타일에 바인딩하지 않습니다.
- 콘텐츠 카드 표면(채움·테두리·그림자·블러)은 모든 컴포넌트에서 같은 `color/card/*`, `effect/card/*` 변수에 바인딩되어 있어, 변수만 바꾸면 모든 카드가 함께 바뀝니다.

## 글래스 적용 범위

- **시스템 크롬** (내비게이션 바, 탭 바, 세그먼트 컨트롤, 툴바 버튼): iOS 26+ Apple Liquid Glass를 그대로 쓰고 커스텀하지 않습니다.
- **콘텐츠 카드**: 자체 표면 스타일을 씁니다. 표면 스타일은 [GlassContainer](./components/GlassContainer.md) 한 곳에서만 정의하며, 다른 컴포넌트는 표면을 직접 그리지 않습니다. 스타일이 바뀌면 이 한 곳만 고칩니다.

## 컴포넌트

| 컴포넌트 | 용도 | Swift 타입 |
|---|---|---|
| [TrackRow](./components/TrackRow.md) | 목록의 트랙 행 | `DSTrackRow` |
| [TrackCard](./components/TrackCard.md) | 큰 아트 중심 트랙 카드 | `DSTrackCard` |
| [Artwork](./components/Artwork.md) | 앨범아트 이미지 | `DSArtwork` |
| [Chip](./components/Chip.md) | 필터·태그·입력 칩 | `DSChip` |
| [SearchField](./components/SearchField.md) | 검색 입력창 (시스템 크롬 참고, 앱은 시스템 검색바 — [ADR-0009](../adr/ADR-0009-system-chrome-platform-native.md)) | `DSSearchField` (카탈로그용) |
| [Button](./components/Button.md) | 버튼 | `DSButton`, `DSIconButton` |
| [SegmentedControl](./components/SegmentedControl.md) | 보기 전환 (시스템, 사용 규칙만) | `UISegmentedControl.applyDSStyle()` |
| [SectionHeader](./components/SectionHeader.md) | 구역 제목 | `DSSectionHeader` |
| [EmptyState](./components/EmptyState.md) | 빈 화면 안내 | `DSEmptyState` |
| [LoadingIndicator](./components/LoadingIndicator.md) | 로딩 표시 | `DSLoadingIndicator` |
| [Toast](./components/Toast.md) | 짧은 결과 알림 (신규) | `DSToast`, `dsToast` |
| [RankBadge](./components/RankBadge.md) | 차트 순위 | `DSRankBadge` |
| [TrendIndicator](./components/TrendIndicator.md) | 순위 등락 | `DSTrendIndicator` |
| [PodiumCard](./components/PodiumCard.md) | 차트 1~3위 카드 | `DSPodiumCard` |
| [GlassContainer](./components/GlassContainer.md) | 콘텐츠 카드 표면 | `DSGlassContainer`, `dsSurface` |
| [BlurredBackdrop](./components/BlurredBackdrop.md) | 화면 배경 장식 | `DSBlurredBackdrop` |

`System / TabBar`는 시스템 탭 바(떠 있는 Liquid Glass)의 앱 스타일(`color.tabBar.selected` #7DDEF5, `color.tabBar.normal` 흰색 60%)을 기록한 참고용이며 디자인 시스템 컴포넌트로 구현하지 않습니다.

공통 원칙: 컴포넌트는 시각 상태만 갖고 제스처는 기능 모듈의 셀/화면이 처리합니다. 디자인 시스템 모듈은 도메인 모델에 의존하지 않고 원시 값(제목, 아티스트, 이미지 소스)만 받습니다.
