# [ARC-016] 전역 무충돌 원터치 보관 제스처 및 시간차 온보딩 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 검색, 날씨 추천, 차트, 음악 디깅 전역 | `Features/Search`, `Features/Weather`, `Features/Chart`, `Features/Digging`, `Features/Archive` | 2026-10-22 |

---

## 1. 정책 개요
사용자가 앱 전역(음악 디깅, 날씨 추천, 차트, 검색 화면)에서 음악을 탐색하다가 마음에 드는 곡을 발견했을 때, 별도의 수기 입력 폼(`AddArchiveView`) 진입 없이 **0.1초 만에 즉시 보관함에 담을 수 있는 무충돌 원터치 보관 제스처**를 규정합니다.
앨범 커버를 1픽셀도 가리지 않고 기존 탭/롱프레스 동작과 충돌하지 않도록 인터랙션을 설계하며, 사용자가 제스처를 자연스럽게 인지할 수 있도록 **시간차 순차 온보딩(Sequential Onboarding)**을 제공합니다.

---

## 2. 제스처 인터랙션 규격 (Interaction Rules)

| 제스처 구분 | UI 형태 | 동작 및 반응 기준 | 피드백 / 시각 효과 |
| :--- | :--- | :--- | :--- |
| **[ARC-016-A]<br/>리스트형 스와이프 보관** | 테이블 / 컬렉션 리스트 행(Row) | 리스트 셀을 좌측으로 스와이프 시 초록색 `[🔖 보관]` 액션 버튼 노출, 탭 시 즉시 보관함 적재 | 기존 `trendLabel` 및 텍스트 레이아웃 불변 유지 |
| **[ARC-016-B]<br/>카드형 더블탭 즉시 보관** | 카드형 뷰 / 포디움 뷰 앨범 커버 | 0.35초 내에 앨범 커버를 2회 연속 탭(Double Tap) 시 기본 보관함 즉시 적재 | 중앙에 🔖 북마크 아이콘 0.3초 팝업 + `UIImpactFeedbackGenerator(.medium)` 햅틱 |
| **[ARC-016-C]<br/>3대 제스처 배타적 공존** | 앨범 커버 및 셀 전체 | 단일 탭 / 롱프레스 / 더블탭 3가지 인터랙션의 상호 간섭 원천 차단 | - **단일 탭(Single Tap)**: 기존 동작 (Spotify 딥링크 또는 디깅 시드 교체)<br/>- **롱프레스(Long Press)**: [COM-009](../COM/COM-009-global-audio-preview.md) 30초 미리듣기 (Peek & Play)<br/>- **더블 탭(Double Tap)**: ARC-016 보관함 즉시 저장 |

---

## 3. 온보딩 가이드 규격 (Sequential Onboarding)

* **[ARC-016-D] 시간차 순차 안내**:
  1. **1단계 (최초 진입)**: 보관 안내를 숨기고, [COM-009](../COM/COM-009-global-audio-preview.md)의 오디오 미리듣기 툴팁(*"🎧 꾹 눌러서 30초 미리듣기"*)만 단독 1회 노출합니다.
  2. **2단계 (미리듣기 종료 직후)**: 사용자가 첫 미리듣기를 마치고 손을 뗀 순간(Touch Up), 카드 하단에 2초간 더블탭 보관 넛지를 노출한 후 영구 소멸합니다:
     > `💡 마음에 드셨나요? 톡톡 두 번 쳐서 보관함에 담기 (👆👆)`

---

## 4. 예외 및 연관 정책
- **중복 보관 처리**: 이미 보관함에 존재하는 곡이라도 경고 알럿 없이 중복 저장을 정상 허용합니다 ([ARC-003](./ARC-003-duplicate-save-and-unlimited-quota.md)).
- **오프라인 동작**: 오프라인 상태에서도 기기 로컬 SwiftData에 0.1초 내 즉시 저장됩니다 ([ARC-018](./ARC-018-archive-client-server-sync.md)).
- **연관 정책 / 안건**:
  - [ARC-017: 자유 커스텀 태그 시스템](./ARC-017-custom-tagging-system.md) (즉시 보관 후 미니 태그 팝오버 연계)
  - [ARC-018: 보관함 클라이언트-서버 동기화](./ARC-018-archive-client-server-sync.md)
  - [COM-009: 전역 음악 미리듣기](../COM/COM-009-global-audio-preview.md) (제스처 공존 및 순차 온보딩)
  - [ADR-0005: 커스텀 태깅 및 무충돌 원터치 보관 아키텍처](../../adr/ADR-0005-custom-tags-and-no-collision-bookmark.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- iOS: `MusicSearch/Features/TrackSearch/Presentation/Views/TrackSearchCell.swift` (좌측 스와이프 액션 바인딩)
- iOS: `MusicSearch/Features/MusicDigging/Presentation/Views/Components/TrackCardView.swift` (더블탭 제스처 및 애니메이션)
- iOS: `MusicSearch/Features/WeatherRecommendation/Presentation/Views/WeatherRecommendationView.swift`
- iOS: `MusicSearch/Features/Chart/Presentation/Views/ChartListView.swift`
- iOS: `MusicSearch/Core/DesignSystem/Sources/BookmarkFeedbackOverlay.swift` (0.3초 북마크 팝업 애니메이션)

### 시퀀스 다이어그램
```mermaid
sequenceDiagram
    autonumber
    actor User as 사용자
    participant Card as Track Card View
    participant Audio as AudioPreviewService (COM-009)
    participant Repo as ArchiveRepository (SwiftData)

    Note over User,Card: 1단계: 첫 진입 시 미리듣기 툴팁만 노출
    User->>Card: 롱프레스 터치 (Touch Down)
    Card->>Audio: playPreview() 실행
    User->>Card: 청취 후 손 뗌 (Touch Up)
    Card->>Audio: stopPreview() 정지
    
    Note over Card,User: 2단계: 청취 직후 더블탭 보관 넛지 노출 (2초)
    Card-->>User: 💡 마음에 드셨나요? 톡톡 두 번 쳐서 보관함에 담기

    opt 곡이 마음에 든 경우
        User->>Card: 더블 탭 (Double Tap 0.35s 내)
        Card->>Card: 🔖 팝업 애니메이션 & Haptic Feedback
        Card->>Repo: saveArchivedTrack(track)
        Repo-->>Card: 저장 완료 (SwiftData 반영, 0.1s)
    end
```
</details>
