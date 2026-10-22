# [ADR-0004] iTunes Search API 기반 인앱 오디오 미리듣기 및 롱프레스(Peek & Play) UX 채택

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-10-22 | `MusicSearch` (iOS 전역) | [COM-009](../policies/COM/COM-009-global-audio-preview.md), [ARC-016](../policies/ARC/ARC-016-no-collision-one-touch-bookmark.md), [ADR-0005](./ADR-0005-custom-tags-and-no-collision-bookmark.md) |

---

## 1. 배경
현재 `MusicSearch`는 음악 추천, 디깅, 차트 화면에서 곡을 탐색할 때 곡의 분위기와 멜로디를 사전에 확인(미리듣기)할 수 없어, 사용자가 매번 Spotify 앱으로 이탈해야만 했습니다.
또한 Spotify API의 `preview_url` 제공 중단/제한 정책으로 인해 클라이언트에서 무료로 안정적인 음원 샘플을 획득할 경로가 축소되었습니다.

본 결정은 **인프라/개발자 계정 비용 0원 유지**를 원칙으로 하면서, 기존의 단일 탭 동작(딥링크, 디깅 시드 변경) 및 보관 제스처([ARC-016](../policies/ARC/ARC-016-no-collision-one-touch-bookmark.md))와 완벽히 공존하는 **인앱 전역 30초 음악 미리듣기 아키텍처**를 수립하기 위해 채택되었습니다.

---

## 2. 결정

1. **무상 음원 소스로 Apple iTunes Search API 채택**:
   - 엔드포인트: `https://itunes.apple.com/search?term={title}+{artist}&entity=song&limit=1`
   - 유료 Apple Developer Program($99/년) 가입이나 토큰 발급/갱신 없이 전 세계 대다수 정식 음원의 **30초 고음질(256kbps AAC/m4a) 스트리밍 URL을 무료로 획득**합니다.

2. **롱프레스 기반의 Peek & Play UX 채택**:
   - **누르고 있는 동안 재생**: 최소 0.25초 이상 롱프레스 터치를 유지하는 동안에만 30초 음원이 재생됩니다.
   - **손을 떼면 즉시 페이드아웃 정지**: 사용자가 손을 떼거나 화면 밖으로 드래그하면 즉시 재생이 멈춥니다.
   - **기존 인터랙션 100% 보존**: 1회 탭(Spotify 딥링크 또는 디깅 시드 교체), 더블탭([ARC-016](../policies/ARC/ARC-016-no-collision-one-touch-bookmark.md) 보관함 즉시 저장)과의 터치 충돌을 원천 차단합니다.

3. **단일 오디오 세션 엔진 (`AudioPreviewService`)**:
   - `AVPlayer` 기반 단일 플레이어 세션을 구성하여 한 번에 오직 하나의 트랙만 배타적으로 재생되도록 제어합니다.
   - 기기 무음 스위치 상태에서도 음악 청취가 가능하도록 `AVAudioSession.Category.playback` 모드를 적용합니다.

4. **학습 툴팁 및 예외 피드백**:
   - 최초 1회 화면 진입 시 `🎧 꾹 눌러서 30초 미리듣기` 툴팁을 노출하여 제스처를 안내합니다.
   - iTunes 검색 결과 미리듣기 URL이 존재하지 않는 인디 음원의 경우, **도리도리(Shake) 애니메이션 + 경고 햅틱 + 캡슐 토스트("미리듣기를 지원하지 않는 곡입니다")**로 예외를 우아하게 처리합니다.

---

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **Spotify Web API `preview_url` 활용** | 기존 Spotify 메타데이터와 ID 일치 | Spotify API의 30초 미리듣기 지원이 사실상 폐기/비활성화되어 다수 곡에서 null 반환 |
| **Apple MusicKit SDK 도입** | 네이티브 시스템 플레이어 연동 | 연간 $99 Apple Developer 계정 가입 및 사용자의 Apple Music 유료 구독 필수 (비용 0원 원칙 위배) |
| **재생/정지 토글 버튼(UI) 배치** | 전통적인 플레이어 UX | 리스트와 카드의 미니멀한 앨범 커버 디자인을 심각하게 훼손하고 오터치 유발 |
| **iTunes Search API + Peek & Play (채택)** | 비용 0원, 토큰 불필요, 256kbps 고음질, 기존 탭 동작과의 완벽한 공존 | iTunes 미등록 희귀 인디 트랙의 경우 예외 피드백(Shake + 토스트) 필요 |

---

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 0원의 인프라 비용, 외부 앱 이탈 없는 0.25초 즉시 청음 경험, 기존 앨범 커버 디자인 100% 보존, 빠른 음악 디깅 경험 |
| **감수하는 것** | 곡명/아티스트명 텍스트 기반 검색으로 인한 극소수 동명이곡 매핑 오차 가능성 (검색 쿼리 정규화로 최소화) |
| **감수하는 것** | 롱프레스 제스처 학습을 위한 최초 1회 툴팁 가이드 및 미지원 곡 Shake 피드백 구현 필요 |

---

## 5. 아키텍처 다이어그램

```mermaid
sequenceDiagram
    autonumber
    actor User as 사용자
    participant View as Track Cell / Podium
    participant Service as AudioPreviewService (AVPlayer)
    participant iTunes as Apple iTunes Search API

    User->>View: 롱프레스 터치 (Touch Down >= 0.25s)
    View->>View: 햅틱 피드백 & 0.96x 스케일 다운
    View->>Service: playPreview(track)
    Service->>iTunes: GET /search?term={title}+{artist}&entity=song&limit=1
    iTunes-->>Service: 30s m4a streaming URL
    Service->>Service: AVPlayer 배타적 스트리밍 시작
    Service-->>User: 30초 미리듣기 재생
    User->>View: 손 뗌 (Touch Up)
    View->>Service: stopPreview()
    Service->>Service: 즉시 페이드아웃 및 리소스 해제
```
