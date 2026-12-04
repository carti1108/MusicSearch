# [ADR-0015] 곡·앨범 연결 아카이브 모델 및 0원 2단 재생 전략(iTunes 30초 + 외부 앱)

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-12-03 | `Shared/Core`, `Features/Archive`, `Core/Audio` | [ARC-019](../policies/ARC/ARC-019-album-track-archive-and-anchor.md), [COM-009](../policies/COM/COM-009-global-audio-preview.md), [SET-002](../policies/SET/SET-002-music-app-selection.md), [MAP-002](../policies/MAP/MAP-002-subgenre-crate-listening-and-archiving.md) |

---

## 1. 배경
- 기존 보관함(`ArchivedTrack`)은 단독 곡 저장만 지원해, 앨범 단위 감상과 수록곡 하이라이트·기준점(Anchor) 축적이 불가능했다.
- 새 컨셉의 핵심인 세부장르 크레이트 청음에서 사용자는 빠르게 곡의 사운드를 확인해야 하지만, 개발·테스트 단계에서 유료 Apple Developer 계정이나 스트리밍 유료 SDK에 종속되지 않아야 한다.

## 2. 결정
- **곡·앨범 연결 아카이브 모델**: 아카이브 항목을 `track`과 `album` 모두 지원하도록 확장하고, 앨범 안에서 하이라이트 트랙을 지정·연결하며, 세부장르 대표 기준점(`isAnchor`)을 부여할 수 있게 한다.
- **0원 2단 재생 전략 유지**:
  1. 인앱 청음은 기존 `COM-009`(iTunes Search API 30초 m4a 미리듣기, 무비용·무인증)를 재사용하고, 크레이트 화면에서는 1탭 재생/정지를 추가한다.
  2. 풀곡·앨범 전체 감상은 `SET-002`(고른 음악 앱 딥링크: Spotify / Apple Music, 미지원 곡은 검색 링크 폴백)로 연결한다.

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **단독 곡 모델 유지** | 기존 SwiftData 스키마·동기화 변경 최소화 | 명반·시대 대표작 중심의 깊은 아카이빙과 취향 기준점 형성이 어려움 |
| **Apple MusicKit 인앱 풀곡 재생** | Apple Music 구독자에게 끊김 없는 인앱 전곡 재생 제공 | 개발 단계부터 유료 Apple Developer 계정(연 \$99)이 필수이며, Spotify 유저는 혜택이 없어 1차 범위에서 보류 |
| **Spotify iOS SDK (`App Remote`)** | Spotify 프리미엄 유저 백그라운드 제어 가능 | 세션 끊김·심사 제약 등 유지보수 비용이 높고 앱 미설치 시 동작 불가 |

## 4. 결과 및 트레이드오프
- **얻는 것**: API·개발자 계정 비용 0원으로 즉시 개발·테스트 가능하며, 기존 `AudioPreviewService`와 `MusicApp` 정책을 그대로 재사용한다.
- **감수하는 것**: 인앱 전곡 재생은 지원하지 않으므로 풀곡 감상 시 외부 음악 앱으로 전환해야 한다. 추후 유료 개발자 계정 확보 시 MusicKit을 선택 옵션으로 추가할 수 있다.
