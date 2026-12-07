# [ARC-007] 연도별 폴더의 계층형 3단계 드릴다운 탐색

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 폴더 상세 화면 (`ArchiveRepositoryImpl`, `ArchiveFolderDetailFeature`) | `Features/Archive/ArchiveFolderDetail` | 2026-12-07 |

---

## 1. 정책 개요
대량의 음악이 쌓이는 연도별 폴더(발매연도/청취연도)의 탐색 편의를 위해, **최대 3단계(연도 → 월 → 주차)의 계층형 하위 가상 폴더 드릴다운**을 제공합니다.

---

## 2. 상세 규칙 및 기준
| 폴더 분류 | 탐색 깊이 (Depth) | 계층 드릴다운 흐름 |
| :--- | :---: | :--- |
| **발매연도 / 청취연도** | **3단계** | `연도` → `월 ({MM}월)` → `주차 ({week}주차)` → `트랙 목록` |
| **장르별 / 별점별** | **1단계** | 해당 폴더 탭 즉시 `트랙 목록` 노출 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 주차 계산 기준: 달력의 해당 월 내 주차(`weekOfMonth`)를 사용합니다.
- 상위 단계로 돌아갈 수 있도록 상단 네비게이션 바의 뒤로가기 타이틀에 현재 상위 폴더명이 반영됩니다.
- 하위 단계에 곡이 1곡 이상 있는 단위만 폴더로 생성됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [ARC-006: 가상 스마트 폴더 4개 분류](./ARC-006-smart-folders-classification.md)
- [ARC-011: 플레이리스트 내보내기](./ARC-011-spotify-exclusive-playlist-export.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/Shared/Domain/Sources/ArchiveRepository+FolderContents.swift:10-108 (ArchiveRepository 기본 구현); MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/ArchiveFolderDetailFeature.swift:78-92`
- 신규 스택: `Shared/Features/ArchiveFolderDetail/Sources/ArchiveFolderDetailInteractor.swift` (하위 폴더 선택을 리스너로 알림), `Shared/Core/Domain/Archive/Sources/UseCases/FetchFolderContentsUseCaseImpl.swift` (#41)
- Shared 조립: `Shared/App/Sources/Root/RootRouter.swift` (폴더 → 상세 → 하위 상세를 아카이브 탭 위에 차례로 쌓고, 닫으면 맨 위부터 뺀다) (#41)
- iOS 화면(#43): `MusicSearch/Screens/Sources/ArchiveFolderDetail/ArchiveFolderDetailScreenView.swift` (하위 폴더 격자 또는 항목 목록), `MusicSearch/Screens/Sources/Root/RootViewController.swift` (상세를 아카이브 탭 내비게이션에 푸시, 닫으면 팝)

### 주요 값 및 원문 표현식
- `최대 깊이 3단계 (연도 -> 월 -> 주차 -> 트랙 목록), 주차: weekOfMonth`

### 검증 방법
- `Shared/Features/ArchiveFolderDetail/Tests/ArchiveFolderDetailInteractorTests`: 연도 폴더는 월 폴더, 장르 폴더는 항목 목록. `Shared/Core/Domain/Archive/Tests/FetchFolderContentsUseCaseTests`. `Shared/App/Tests/RootRoutingTests`: 폴더·상세 쌓기, 상세 닫기, 폴더 닫기, 뒤로 가기

### 비고
- `없음`

### 변경 이력
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-24 폴더 나누기 로직을 ArchiveRepository 기본 구현으로 이동, 연·월·주차는 그레고리력 기준 (규칙 변경 없음)`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
- `2026-12-06 Shared Root 조립 근거 코드·검증 방법 추가 (규칙 변경 없음, #41)`
</details>
