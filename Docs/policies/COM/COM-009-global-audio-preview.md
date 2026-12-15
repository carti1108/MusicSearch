# [COM-009] 전역 음악 미리듣기 및 오디오 세션 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 곡·앨범 검색, 음악 디깅, 아카이브 | `Features/Search`, `Features/TasteMap`, `Features/Digging`, `Features/Archive`, `Core/Audio` | 2026-12-15 |

---

## 1. 정책 개요
사용자가 앱 전역에서 음악을 탐색할 때 곡의 멜로디와 분위기를 확인하기 위해 외부 앱(Spotify)으로 이탈해야 하는 불편을 해소하고, 별도의 유료 개발자 계정 비용 없이 **Apple iTunes Search API 기반 30초 고음질(256kbps m4a) 스트리밍 음원을 재생 버튼 1탭으로 즉시 청취**할 수 있는 전역 오디오 재생 정책을 규정합니다.

---

## 2. 제스처 인터랙션 규격 (Interaction Rules)

| 규격 ID | UI 대상 | 규칙 및 동작 기준 | 시각 및 햅틱 피드백 |
| :--- | :--- | :--- | :--- |
| ~~**[COM-009-A]**~~ *(폐기)* | ~~앨범 커버 / 셀 전역~~ | ~~Peek & Play: 롱프레스(0.25초 이상) 시 재생, 손을 떼면 페이드아웃 정지~~ → 2026-12-11 폐기. 미리듣기는 각 화면의 **재생 버튼 1탭**으로만 시작·정지한다 | — |
| ~~**[COM-009-D]**~~ *(폐기)* | ~~학습 툴팁 가이드~~ | ~~`🎧 꾹 눌러서 30초 미리듣기` 툴팁 1회 노출~~ → 2026-12-11 폐기. 가르칠 제스처(COM-009-A)가 없어졌다 | — |

---

## 3. 오디오 재생 및 예외 처리 규격 (System & Error Rules)

1. **[COM-009-E] 단일 재생 배타성 (Single Active Track)**:
   - 앱 내에서는 항상 단 하나의 트랙만 재생됩니다. 새 곡을 재생하면 이전 재생은 즉시 정지 및 캐시 자원이 해제됩니다.
2. **[COM-009-F] 음원 미지원 예외 피드백**:
   - iTunes Search 결과 30초 미리듣기 URL이 존재하지 않거나 음원 서비스 제외 곡인 경우:
     - 앨범 커버 또는 카드가 좌우로 가볍게 흔들리는 **도리도리(Shake) 애니메이션** 적용
     - `UINotificationFeedbackGenerator(.warning)` 경고 햅틱 제공
     - 하단 미니 캡슐 토스트: `미리듣기를 지원하지 않는 곡입니다` (2.5초간 노출, 액션 없는 토스트 기본값 `DSToastItem`)
3. **[COM-009-G] 무음 모드 소리 출력**:
   - 기기가 물리적 무음 스위치(Silent Mode) 상태여도 음악 탐색 앱의 사용성을 보장하기 위해 `AVAudioSession.Category.playback` 모드를 엄격히 준수합니다.
4. **[COM-009-H] 미리듣기 URL 출처**:
   - 앱 안 검색 결과는 Spotify([ADR-0025](../../adr/ADR-0025-spotify-search-via-backend-until-release.md))라 미리듣기 URL이 없습니다. 재생을 누를 때 `title + artist`로 iTunes Search를 1회 조회해 URL을 얻습니다.
   - 기존 아카이브 항목 등 다른 출처의 항목도 같은 방식으로 얻습니다.
5. **[COM-009-I] 다른 앱 오디오 복귀**:
   - 미리듣기가 정지·종료·실패하면 오디오 세션을 비활성화하면서 다른 앱에 알려(`notifyOthersOnDeactivation`), 사용자가 듣던 다른 앱 음악이 다시 재생되게 합니다.
6. **[COM-009-J] 백그라운드 재생**:
   - 미리듣기 중 앱을 벗어나도(홈 화면, 외부 앱 열기, 화면 잠금) 30초가 끝날 때까지 계속 재생합니다.
   - 재생 중에는 잠금화면·제어 센터에 곡 제목, 아티스트, 커버, 진행 시간을 보입니다. 정지하면 지웁니다.
   - 잠금화면·제어 센터·이어폰의 일시정지(재생/일시정지 토글 포함)는 **정지**로 처리하고 진행 바를 처음으로 돌립니다. 미리듣기에는 일시정지 상태가 없습니다.
7. **[COM-009-K] 끼어들기 정지**:
   - 전화, Siri, 다른 앱 재생 등으로 오디오가 끊기면 정지로 처리하고 진행 바를 처음으로 돌립니다. 끼어들기가 끝나도 자동으로 다시 재생하지 않습니다.

---

## 4. 예외 및 연관 정책
- **기존 탭 제스처 보존**: 커버를 가볍게 1회 탭(Short Tap)하는 기존 동작(Spotify 딥링크 또는 디깅 시드 교체)은 그대로 보존됩니다.
- **연관 정책 / 안건**:
  - [ARC-016: 전역 무충돌 원터치 보관 제스처](../ARC/ARC-016-no-collision-one-touch-bookmark.md) (미리듣기 종료 직후 2초 더블탭 온보딩 연계)
  - [ADR-0004: iTunes Search API 기반 인앱 오디오 미리듣기 아키텍처](../../adr/ADR-0004-global-audio-preview-and-itunes-search-api.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- (구현 예정, Phase 3) 이전에 적혀 있던 `iTunesSearchAPIClient.swift`, `AudioPreviewService.swift`, `PreviewTooltipView.swift`, `ShakeAnimation.swift`는 현재 저장소에 없습니다.

### 시퀀스 다이어그램
```mermaid
sequenceDiagram
    autonumber
    actor User as 사용자
    participant View as Track Cell
    participant Service as AudioPreviewService (AVPlayer)
    participant iTunes as iTunes Search API

    User->>View: 재생 버튼 탭
    View->>Service: playPreview(track: Track)
    alt URL 메모리 캐시 있음
        Service->>Service: 캐시된 previewUrl로 즉시 재생 시작 (0ms 지연)
    else URL 캐시 없음
        Service->>iTunes: GET /search?term={title}+{artist}&entity=song&limit=1
        iTunes-->>Service: previewUrl (30s m4a) 반환
        Service->>Service: AVPlayer 스트리밍 재생 시작
    end

    alt 그대로 둠 (앱을 벗어나도 계속)
        Service-->>User: 30초 오디오 스트리밍 출력 (30초 후 자동 정지)
    else 정지 버튼 / 잠금화면 일시정지 / 끼어들기
        View->>Service: stopPreview()
        Service->>Service: 부드러운 페이드아웃 & AVPlayer 정지
    end
    Service->>Service: 세션 비활성화 (다른 앱 오디오 복귀)
```
### 비고
- `토스트 노출 시간과 썸네일 크기는 디자인 시스템 이전 계획에서 DSToast·DSTrackRow로 바꿀 때 적용한다.`

### 변경 이력
- `2026-12-15 크레이트 삭제로 적용 범위에서 세부장르 크레이트 제외 (재생 규칙과 코드는 유지)`
- `2026-12-11 롱프레스 Peek & Play(COM-009-A)와 학습 툴팁(COM-009-D) 폐기, 재생 버튼 1탭으로만 재생. 다른 앱 오디오 복귀(COM-009-I), 백그라운드 재생·잠금화면 표시(COM-009-J), 끼어들기 정지(COM-009-K) 추가 (#45)`
- `2026-12-15 검색 결과가 Spotify(ADR-0025)라 미리듣기는 재생할 때 iTunes Search로 1회 조회 (COM-009-H)`
- `2026-12-04 차트 폐기(ADR-0014)로 COM-009-B·C 삭제, 툴팁 위치를 검색·크레이트로 변경, 미리듣기 URL 출처(COM-009-H) 추가, 없는 구현 근거 코드 정정 (ADR-0018)`
- `2026-10-24 토스트 노출 시간 1.5초→2.5초, 리스트 썸네일 표기 48pt (디자인 시스템 기준, 이전 후 적용)`
</details>
