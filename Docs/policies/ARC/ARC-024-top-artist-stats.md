# [ARC-024] 많이 들은 아티스트 통계

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 통계 탭 · 폴더 상세(아티스트) | `Shared/Core/Domain/Archive`, `Shared/Features/Stats`, `Shared/App`, `MusicSearch/Screens` | 2026-12-15 |

---

## 1. 정책 개요
아카이브 기록으로 내가 많이 들은 아티스트를 하단 **통계** 탭에 보여 줍니다. 아티스트를 누르면 그 아티스트의 기록 목록을 엽니다. 아카이브 홈에 있던 대시보드 수치(총 기록·최빈 장르, [ARC-008](./ARC-008-main-list-sorting-and-dashboard.md))는 이 탭의 요약 줄로 옮깁니다. 한 아티스트를 깊게 파는 아티스트 페이지(디스코그래피 타임라인, 인터뷰·방송 링크)는 추후 범위입니다(#82).

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **위치** | 하단 탭 `통계`. 탭 순서는 아카이브 · 지도 · 통계 · 설정 |
| **집계 대상** | 곡 기록과 앨범 기록 모두. 기록 하나가 그 기록의 아티스트마다 1건씩 올린다 |
| **아티스트 나누기** | `feat.`·`ft.`·`featuring`(대소문자 무시)과 `, `(쉼표+공백)에서 나눠 참여 아티스트마다 1건씩 센다. `&`·`x`·`and`에서는 나누지 않는다(팀 이름 보호) |
| **같은 아티스트** | 앞뒤 공백을 빼고, 대소문자와 연속 공백만 다른 이름은 같은 아티스트로 본다. 한 기록 안에 같은 아티스트가 두 번 나와도 1건 |
| **표시 이름** | 그 아티스트의 가장 최근(`listenDate`) 기록에 적힌 표기 |
| **순위** | 기록 수가 많은 순 → 같으면 최근에 들은 순 → 같으면 이름 순 |
| **요약 줄** | 총 기록 수 · 아티스트 수 · 가장 많은 장르. 장르 건수가 같으면 장르 ID 이름순으로 앞선 장르, 장르가 없으면 `없음` |
| **1위 카드** | 순위 `01`, 1위 아티스트의 가장 최근 기록 아트워크, `{n}곡 · 전체 기록의 {p}%` |
| **목록** | 2위부터 끝까지. 순위, 썸네일, 1위 대비 비율 막대, `{n}곡` |
| **아티스트 누르기** | 그 아티스트의 기록 목록(최신순)을 시트로 연다. 폴더 상세 화면을 그대로 쓴다([ARC-006](./ARC-006-smart-folders-classification.md) `아티스트` 폴더) |
| **갱신** | 탭이 보일 때마다 다시 센다. 기록을 추가하거나 지우면 바로 반영된다 |
| **단위** | 앨범 기록도 세지만 폴더 표시([ARC-006](./ARC-006-smart-folders-classification.md))와 맞춰 `{n}곡`으로 쓴다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 기록이 0건이면 제목 `아직 쌓인 통계가 없어요`, 본문 `아카이브에 곡이나 앨범을 기록하면 많이 들은 아티스트와 장르 통계가 여기 모여요.`, 버튼 [아카이브로 이동]을 보인다. 버튼을 누르면 아카이브 탭으로 간다.
- 아티스트가 1명뿐이면 1위 카드만 보이고 목록 구역은 숨긴다.
- 1위 카드의 [이 아티스트 기록 보기]와 목록 줄을 누르면 그 아티스트의 기록 목록 시트를 연다.

---

## 4. 예외 및 연관 정책
- **알려진 한계**: 이름에 `, `가 들어간 아티스트(예: `Tyler, The Creator`)는 둘로 나뉘어 따로 센다. 기록에 아티스트를 이름 목록으로 저장하게 되면 고친다([OQ-ARC-007](../open-questions.md)).
- **연관 정책 / 안건**:
- [ARC-006: 스마트 폴더](./ARC-006-smart-folders-classification.md) — 폴더 상세의 `아티스트` 폴더
- [ARC-008: 보관함 메인 목록 정렬](./ARC-008-main-list-sorting-and-dashboard.md) — 대시보드 수치를 이 탭으로 옮김
- [ARC-015: 세부장르](./ARC-015-predefined-genres-metadata-scope.md) — 가장 많은 장르의 표시 이름

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 참여 아티스트 나누기·같은 아티스트 판단: `Shared/Core/Domain/Archive/Sources/Entities/ArtistName.swift`
- 집계·순위·요약: `Shared/Core/Domain/Archive/Sources/Entities/ArtistStats.swift`, `UseCases/FetchArtistStatsUseCase.swift`
- 아티스트 폴더: `FolderType.artist(key:)`, `FetchFolderContentsUseCaseImpl`
- 화면 상태·누르기: `Shared/Features/Stats/Sources/StatsInteractor.swift`
- 탭·시트 연결: `Shared/App/Sources/Root/RootRouter.swift`(`routeToArtistFolder`, `refreshAfterSave`)
- iOS 글자·비율·화면: `MusicSearch/Screens/Sources/Stats/StatsDisplay.swift`, `StatsScreenView.swift`, `Root/RootViewController.swift`

### 주요 값 및 원문 표현식
- `통계`, `많이 들은 아티스트`, `아직 쌓인 통계가 없어요`, `아카이브로 이동`, `이 아티스트 기록 보기`, `{n}곡 · 전체 기록의 {p}%`
- 나누는 표기: `feat.`·`ft.`·`featuring`, `, `

### 검증 방법
- `cd Shared && swift test --filter 'ArtistNameTests|FetchArtistStatsUseCaseTests|FetchFolderContentsUseCaseTests|StatsInteractorTests|StatsRoutingTests'`
- `IOSScreensTests/StatsDisplayTests` (스킴 `IOSScreens`)
- 눈으로: `SharedFeatureStatsExample` 앱의 여러 아티스트·1명·빈 기록 메뉴

### 변경 이력
- `2026-12-15 제정: 통계 탭 신설, 참여 아티스트별 기록 수 집계(곡·앨범 모두), 1위 카드 + 비율 막대 목록, 아티스트 누르면 기록 목록 시트, 대시보드 수치를 요약 줄로 옮김 (#82)`

</details>
