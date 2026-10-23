# 인수인계: 디자인 시스템 기반 계획 (Windows → Mac)

- 계획: [2026-10-23-design-system-foundation.md](./2026-10-23-design-system-foundation.md)
- 설계: [2026-10-23-design-system-design.md](../specs/2026-10-23-design-system-design.md) (§8 변경 이력 필독)
- 브랜치: `docs/design-system-spec`
- 실행 방식: superpowers:executing-plans (인라인). 남은 작업이 끝나면 브랜치 전체를 리뷰어 1회 검토.

## 상태

| Task | 상태 |
|---|---|
| 1 토큰 초안·검증기 | 완료 |
| 2 Swift 코드 생성·불일치 검사 | 완료 (`DesignTokens.swift`는 아직 컴파일 확인 전) |
| 3 Swift 토큰 타입·`MSDesignSystemTests` | **다음 작업 (맥)** |
| 4 컴포넌트 명세 | 완료 (16종, PodiumCard 포함) |
| 5 Figma 초안 | 완료 (실제 앱 기준 재구성) |
| 6 Figma → JSON 가져오기·ADR-0008 | 완료 |
| 7 Figma 확정 게이트 | 사용자가 Figma를 보고 확정한다고 말하면 진행 |

## 맥에서 시작하기

1. `git fetch && git checkout docs/design-system-spec && git pull --rebase`
2. 진행 기록 복원: 아래 "진행 기록" 블록을 `.superpowers/sdd/2026-10-23-design-system-foundation/progress.md`로 저장 (`.superpowers/`는 gitignore 대상이라 저장소로 넘어오지 않음).
3. Task 3 실행. 확인할 점:
   - 생성 코드가 쓰는 이니셜라이저: `DSColorToken(rgb:alpha:)`, `DSTypographyToken(family:size:lineHeight:weight:letterSpacing:textStyle:)`.
   - `TextStyle`에 필요한 케이스는 계획 그대로 9개이며, 새 스타일 `display.xl`·`rank.lg`·`rank.md`는 `largeTitle`로 매핑됨 (`Tools/design-tokens/config/ios-text-styles.json`). 굵기 900(`rank.*`)은 `.black`.
   - `MSDesignSystem`의 sources를 `DesignSystem/Sources/**`로 좁혀야 테스트 폴더가 프레임워크에 섞이지 않음.
4. 시뮬레이터로 앱 화면을 캡처해 Figma Screens와 비교할 수 있음 (설정·기록 추가 시트는 아직 Figma에 없음).

## 작업 환경 메모

- Figma 파일: https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz (Starter 요금제, MCP 호출 월 20회 — 이번 달 소진). Figma 수정은 `Tools/figma-builder` 플러그인을 고치고 사용자가 데스크톱 앱에서 실행.
- 토큰 반영 절차: `Docs/design-system/README.md` "Figma → 코드 반영 절차" (Tokens Studio에서 기존 세트 삭제 → Import variables → Export → `npm run import -- <폴더>` → `build` → `check`).
- 사용자는 Figma를 처음 써 봄. Figma 작업 안내는 한국어 UI 기준으로 클릭 단위로 설명할 것.

## 진행 기록 (progress.md 원본)

```text
# SDD ledger — plan: Docs/superpowers/plans/2026-10-23-design-system-foundation.md
Spec: Docs/superpowers/specs/2026-10-23-design-system-design.md
Setup: Ruling: no separate worktree; work on feature branch docs/design-system-spec (not main) — user started inline here — cost if wrong: none, branch isolates work
Setup: Ruling: execution order on Windows is 1,2,4,5,6; Task 3 (Mac) and 7 (user gate) deferred — user asked for Windows tasks — cost if wrong: generated Swift uncompiled until Task 3 on Mac
Pre-flight:
| T1→T2 | validateTokens + token paths → build/formatSwift | consistent |
| T2→T3 | generated calls DSColorToken(rgb:alpha:), DSTypographyToken(family:size:lineHeight:weight:letterSpacing:textStyle:) → T3 inits | consistent |
| T1→T4 | semantic paths → component docs | consistent (checked in T4 step 2) |
| T4→T5 | Figma variant property table → Figma components | consistent |
| T5→T6 | Figma export files → importTokens | format unknown until T5; T6 adapts helpers to real format (planned) |
Task 1: Ruling: style-dictionary pinned to 5.6.0 instead of plan's 4.x — 5.x is the current major and 5.6.0 is >2 weeks old (5.7.0 too new) — cost if wrong: API differences fixed in Task 2
Task 1: Ruling: added extra test 'rejects non 6-digit hex' — contrastRatio contract says 6-digit only — cost if wrong: none
Task 1: complete (commits 0ec644c..84d4bf3, tests: bash -c 'cd Tools/design-tokens && npm test && npm run validate' → OK: ../../Docs/design-system/tokens/tokens.json)
Task 2: Ruling: isUpToDate lives in src/up-to-date.js and shared generation in src/generate.js (plan named only check.js) — importing a CLI from tests would execute it — cost if wrong: file move
Task 2: complete (commits 84d4bf3..2a7edde, tests: bash -c 'cd Tools/design-tokens && npm test && npm run check' → DesignTokens.swift is up to date.)
Task 4: Ruling: doc-path check treats a path as valid if it is a token or a prefix of one (typography styles cited at style level) — plan said compare to REQUIRED_TOKENS·typography paths — cost if wrong: none
Task 4: complete (commits 2a7edde..37ad9d9, tests: bash -c 'cd Tools/design-tokens && npm test && npm run check' → DesignTokens.swift is up to date.)
Task 5: Ruling: connector path (use_figma Plugin API can create variables/components/frames) — cost if wrong: none
Task 5: Ruling: mono/sm text style uses Roboto Mono in Figma (SF Mono unavailable); fontFamily variable stays 'SF Mono' and is not bound on that style — keeps tokens.json/iOS truthful — cost if wrong: Figma mono preview differs slightly
Task 5: Ruling: skipped get_libraries/search_design_system — new empty file, design SSOT is our own tokens, no external library reuse wanted — cost if wrong: none
Task 5: Ruling: Figma text styles use Inter (and Roboto Mono) as stand-ins; fontFamily variables stay "SF Pro"/"SF Mono" and are unbound — SF Pro is listed but renders with width 0 in shared Figma — cost if wrong: Figma preview metrics differ slightly from iOS
Task 5: Ruling: rank.other re-aliased gray.300 → gray.550 and pair rank.other×background.base added to CONTRAST_PAIRS (test RED 1.8:1 → GREEN) — RankBadge spec says the number carries information — cost if wrong: one alias
Task 5: Ruling: GlassContainer single-definition is realized in Figma via shared color/card/* + effect/card/* variable bindings, not nested instances — cost if wrong: restructure components later
Task 5: BLOCKED: Figma MCP Starter-plan call limit reached. Pending in Figma: (a) re-alias semantic color/rank/other → primitive color/gray/550, (b) TrendIndicator variants fixed width 32 + centered. Step 4 verification evidence so far: 118 variables created from the same flattened tokens.json list (24 primitive + 94 semantic)
Task 5: user applied pending Figma fixes (rank/other alias → gray/550, TrendIndicator fixed 32 centered) manually; not re-verified via MCP (limit) — Task 6 round-trip test is the verification
Task 6: Ruling: export method = Tokens Studio plugin run by the user (user-approved) — Figma MCP Starter limit is 20 calls/month — cost if wrong: import adapter rewrite
Task 5: complete (commits 37ad9d9..8cd2ecf, tests: bash -c 'cd Tools/design-tokens && npm test && npm run check' → DesignTokens.swift is up to date.)
Task 6: Ruling: importTokens takes Tokens Studio sets [{name:'<collection>/<mode>', tokens}] and the CLI takes the export folder (plan said object[]/file list) — matches the real export layout — cost if wrong: CLI arg change
Task 6: Ruling: Figma export had rank.other → gray.500 (repo had gray.550 from my suggestion); applied Figma value per SSOT, contrast ~6:1 passes — cost if wrong: user re-exports with 550
Task 6: Ruling: Figma draft rebuilt via a dev plugin (Tools/figma-builder) run by the user, matching the shipped app (README screenshots + code values); adds PodiumCard, System/TabBar reference, cover-flow screens — first draft ignored real app visuals — cost if wrong: spec/docs must follow (pending)
Task 6: Ruling: rank color tokens (+ yellow/orange primitives) deleted per user decision via plugin REMOVED_VARIABLES; procedure now deletes Tokens Studio sets before Import (Import never removes) — cost if wrong: re-add in Figma
Task 6: complete (commits 8cd2ecf..54a8120, tests: bash -c 'cd Tools/design-tokens && npm test && npm run validate && npm run check' → DesignTokens.swift is up to date.)
```
