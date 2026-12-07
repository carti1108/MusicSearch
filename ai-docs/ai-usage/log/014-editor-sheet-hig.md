# 2026-12-07 · 기록 시트 HIG 정리와 닫기 확인 (#43-b 후속)

> 요약: 시뮬레이터에서 기록 시트가 모달처럼 보이지 않는다는 지적을 받고 Apple HIG(Sheets·Modality)와 대조했다. 시트 위에 검색 시트를 겹쳐 띄우던 것을 없애 검색은 홈 위에 쌓고(push) 곡을 고르면 기록 시트를 띄우는 순서로 바꾸고, 시트 손잡이와 쓸어내리기를 켜고, 바뀐 내용이 있으면 닫기 전에 확인하는 새 정책 ARC-020을 정해 구현했다.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- "모달 꼬라지가 왜 저러지", "모달이면 모달답게 떠야될듯 손잡이가 있던지, HIG는 지킨거임?" → 제안안 "그렇게 진행", ARC-020 "초안대로 승인". 검정 배경은 유지.
- 시트 안 검색(뒤로 버튼)을 본 뒤 "모달에 백버튼 있는건 이상하지 않냐, 추가나 검색이나 둘 중 하나는 push" → A안(검색 push → 기록 모달), 저장 뒤 검색 화면에 남기.

## AI 산출물
- 정책: ARC-020 신규(기록 시트 닫기 확인), ARC-014 문구 추가, CHANGELOG, 정책 목록 2곳, `Docs/design-system/screens.md`
- Shared: Root가 ＋에 검색을 아카이브 탭 위에 쌓고(`routeToSearch`), 검색에서 고르면 `.searchedTrack`·`.searchedAlbum`, 직접 입력이면 `.new`로 기록 시트를 연다. 검색 화면에 `manualEntryTapped`·`closeTapped`. 기록 화면은 검색 자식·슬롯·`isSearchAvailable`을 없애고 `StateViewContract`로 바뀜
- Shared `ArchiveEditor`: `hasUnsavedChanges`, `dismissConfirmation`(`ArchiveEditorDismissConfirmation`), 동작 `discardConfirmed`·`dismissConfirmationCancelled`. `closeTapped`은 저장 중이면 무시, 변경 없으면 닫기, 있으면 확인 창
- iOS `IOSScreens`: `SheetHostedScreen`(쓸어내리기 막기·시도를 닫기 동작으로 알림), 검색 화면 뒤로·직접 입력 버튼, 기록 시트에서 검색 버튼 제거, `RootViewController` 시트 손잡이, 기록 화면 액션 시트, 들은 날 날짜 한국어 표시
- 테스트: Shared 6건, iOS 8건 추가·수정
- Example(µFeature 6절): `SharedFeatureArchiveEditorExample`(새 기록·검색한 곡·앨범·수정으로 시트 열기), `SharedFeatureSearchExample`(결과 있음·없음·연결 실패). `MusicSearch/Screens/Examples/`, 실제 Data 대신 `UseCaseImpl` + Shared Testing 가짜 저장소, 네트워크 없음
- 정책: ARC-004 외부 음원 검색 버튼 규칙을 "기록 시트에 없음, 검색은 홈 ＋에서"로 수정

## 사람의 판단
- 검정 배경은 문제가 아니라고 정함. 손잡이가 있는 모달 모양을 요구.
- ARC-020 문구·버튼 구성을 초안대로 승인.
- 실제 앱에 Debug용 장르를 끼우지 말고 mock 데이터로 Example에서 돌리라고 지시. 셸 전체 Example이 아니라 화면마다 Example(스킬 기준)로, 기록·검색 두 개부터.
- ARC-004 수정과, 기록 시트에서 검색을 없애며 바뀐 기존 테스트 기대값을 승인.

## 검증
- 각 단계 RED(타입·멤버 없음 빌드 실패) 후 GREEN.
- Shared `swift test` 전체 통과, `IOSScreens` 28건 통과, 앱 스킴 빌드 성공, 아키텍처 린트 위반 0건.

## 검증하지 못한 것
- 저장 중 닫기 무시: 테스트 저장소가 즉시 저장해 저장 중 상태를 붙잡지 못했다.
- 실제 손 제스처(쓸어내리기·뒤로 가기)는 시뮬레이터에서 사용자가 확인한다.

## AI의 판단과 정정
- 처음 #42 화면 설계에서 검색을 기록 시트의 자식 시트로 정했는데, HIG의 "시트는 한 번에 하나"와 어긋났다. 먼저 iOS에서만 시트 안 다음 화면으로 바꿨으나, 모달 안 뒤로 버튼이 어색하다는 지적에 Shared 화면 순서 자체를 검색 → 기록으로 바꿨다.
- 저장이 안 된다는 지적에 처음엔 로컬 백엔드를 띄우려 했고(Java 없음으로 실패), 다음엔 셸 전체를 띄우는 Example 하나를 제안했다. 둘 다 µFeature 스킬의 "화면마다 Example, UseCase 대역을 꽂는다"와 어긋나 화면별 Example로 바꿨다.
- 첫 구현에서 모든 모달에 `isModalInPresentation = true`를 걸어 쓸어내리기를 막았던 것을, 화면 상태(바뀐 내용·저장 중)에 따라 막도록 바꿨다.

## 근거 링크
- 이슈 #43, ARC-020, ARC-014, PR #60, Apple HIG Sheets·Modality
