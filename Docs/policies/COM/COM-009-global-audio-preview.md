# [COM-009] 전역 음악 미리듣기(Peek & Play) 및 오디오 세션 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 날씨 추천, 음악 디깅, 차트 포디움/리스트, 트랙 검색 전역 | `Features/Weather`, `Features/Digging`, `Features/Chart`, `Features/Search`, `Core/Audio` | 2026-10-24 |

---

## 1. 정책 개요
사용자가 앱 전역에서 음악을 탐색할 때 곡의 멜로디와 분위기를 확인하기 위해 외부 앱(Spotify)으로 이탈해야 하는 불편을 해소하고, 별도의 유료 개발자 계정 비용 없이 **Apple iTunes Search API 기반 30초 고음질(256kbps m4a) 스트리밍 음원을 롱프레스(Peek & Play) 제스처로 즉시 청취**할 수 있는 전역 오디오 재생 정책을 규정합니다.

---

## 2. 제스처 인터랙션 규격 (Interaction Rules)

| 규격 ID | UI 대상 | 규칙 및 동작 기준 | 시각 및 햅틱 피드백 |
| :--- | :--- | :--- | :--- |
| **[COM-009-A]** | **앨범 커버 / 셀 전역** | **Peek & Play 동작**: 롱프레스(최소 0.25초 이상 유지) 시 30초 미리듣기 재생 시작. 손을 떼거나(Touch Up) 화면 밖으로 드래그(Touch Cancelled) 시 즉시 부드러운 페이드아웃 정지 | 셀 스케일 다운(0.96x) 애니메이션 및 `UISelectionFeedbackGenerator` 햅틱 피드백 |
| **[COM-009-B]** | **차트 터치 영역** | **터치 영역 최적화**: 포디움(1~3위)은 카드 전체 영역, 리스트(4위 이하)는 썸네일(48x48) 대신 **카드 행(Row) 전체 영역**에서 롱프레스 인식 | 스크롤 중 조작 피로도 및 오터치 방지 |
| **[COM-009-C]** | **아티스트 차트** | 아티스트 항목 롱프레스 시 해당 아티스트의 **'1위 대표 인기곡'** 30초 미리듣기를 자동 매핑하여 재생 | 아티스트 음색 즉시 확인 지원 |
| **[COM-009-D]** | **학습 툴팁 가이드** | - 디깅/날씨 화면: 최초 진입 시 첫 번째 셀 커버 위에 툴팁 1회 노출<br/>- 차트 화면: 최초 진입 시 가장 시선이 집중되는 **1위 포디움 카드 상단**에 툴팁 1회 노출 | `🎧 꾹 눌러서 30초 미리듣기` (1회 학습 후 영구 소멸) |

---

## 3. 오디오 재생 및 예외 처리 규격 (System & Error Rules)

1. **[COM-009-E] 단일 재생 배타성 (Single Active Track)**:
   - 앱 내에서는 항상 단 하나의 트랙만 재생됩니다. 새로운 곡을 롱프레스하면 이전 재생은 즉시 정지 및 캐시 자원이 해제됩니다.
2. **[COM-009-F] 음원 미지원 예외 피드백**:
   - iTunes Search 결과 30초 미리듣기 URL이 존재하지 않거나 음원 서비스 제외 곡인 경우:
     - 앨범 커버 또는 카드가 좌우로 가볍게 흔들리는 **도리도리(Shake) 애니메이션** 적용
     - `UINotificationFeedbackGenerator(.warning)` 경고 햅틱 제공
     - 하단 미니 캡슐 토스트: `미리듣기를 지원하지 않는 곡입니다` (2.5초간 노출, 액션 없는 토스트 기본값 `DSToastItem`)
3. **[COM-009-G] 무음 모드 소리 출력**:
   - 기기가 물리적 무음 스위치(Silent Mode) 상태여도 음악 탐색 앱의 사용성을 보장하기 위해 `AVAudioSession.Category.playback` 모드를 엄격히 준수합니다.

---

## 4. 예외 및 연관 정책
- **기존 탭 제스처 보존**: 가볍게 1회 탭(Short Tap)하는 기존 동작(Spotify 딥링크 또는 디깅 시드 교체)은 그대로 보존됩니다.
- **연관 정책 / 안건**:
  - [ARC-016: 전역 무충돌 원터치 보관 제스처](../ARC/ARC-016-no-collision-one-touch-bookmark.md) (미리듣기 종료 직후 2초 더블탭 온보딩 연계)
  - [ADR-0004: iTunes Search API 기반 인앱 오디오 미리듣기 아키텍처](../../adr/ADR-0004-global-audio-preview-and-itunes-search-api.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- iOS: `MusicSearch/Infrastructure/Sources/Network/iTunesSearchAPIClient.swift` (무인증 30초 URL 조회)
- iOS: `MusicSearch/Core/Audio/AudioPreviewService.swift` (`AVPlayer` 기반 단일 세션 오디오 액터)
- iOS: `MusicSearch/Core/DesignSystem/Sources/Tooltip/PreviewTooltipView.swift`
- iOS: `MusicSearch/Core/DesignSystem/Sources/Animation/ShakeAnimation.swift`

### 시퀀스 다이어그램
```mermaid
sequenceDiagram
    autonumber
    actor User as 사용자
    participant View as Track / Podium Cell
    participant Service as AudioPreviewService (AVPlayer)
    participant iTunes as iTunes Search API

    User->>View: 롱프레스 터치 다운 (Touch Down >= 0.25s)
    View->>View: 햅틱 피드백 & 스케일 다운 애니메이션
    View->>Service: playPreview(track: Track)
    alt URL 메모리 캐시 있음
        Service->>Service: 캐시된 previewUrl로 즉시 재생 시작 (0ms 지연)
    else URL 캐시 없음
        Service->>iTunes: GET /search?term={title}+{artist}&entity=song&limit=1
        iTunes-->>Service: previewUrl (30s m4a) 반환
        Service->>Service: AVPlayer 스트리밍 재생 시작
    end

    alt 사용자 터치 유지
        Service-->>User: 30초 오디오 스트리밍 출력 (최대 30초 후 자동 정지)
    else 사용자 손을 뗌 (Touch Up / Cancel)
        User->>View: 손 뗌
        View->>Service: stopPreview()
        Service->>Service: 부드러운 페이드아웃 & AVPlayer 정지
    end
```
### 비고
- `토스트 노출 시간과 썸네일 크기는 디자인 시스템 이전 계획에서 DSToast·DSTrackRow로 바꿀 때 적용한다.`

### 변경 이력
- `2026-10-24 토스트 노출 시간 1.5초→2.5초, 리스트 썸네일 표기 48pt (디자인 시스템 기준, 이전 후 적용)`
</details>
