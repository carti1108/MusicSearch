# [ADR-0016] `carti-RIBs-Swift` 기반 크로스플랫폼 공유 스택 전환 및 `Back/` 슬림화

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-12-03 | `Shared`, `iOS`, `Web`, `Android`, `Back` | [ARC-018](../policies/ARC/ARC-018-archive-client-server-sync.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md), [REC-001](../policies/REC/REC-001-recommendation-engine.md) |

---

## 1. 배경
- 기존 `MusicSearch/` iOS 앱은 UIKit, TCA, 구형 RIBs(`CartiRIBsConcurrency`)가 혼재되어 있고 macOS에서만 빌드·테스트할 수 있어 Windows 작업 환경과의 단절이 컸다.
- 컨셉 피벗을 계기로 향후 iOS뿐 아니라 Web(Wasm+React)·Android(Compose)까지 확장할 수 있는 구조를 갖추되, 1차 완성은 iOS에 집중하고 기존 UIKit/SwiftUI 뷰 중 재사용 가치가 있는 자산은 살려야 한다.
- 동시에 "백엔드가 꼭 필요한가?"를 재검토한 결과, 멀티플랫폼 아카이브 동기화·세부장르 크레이트 즉시 조회(Web CORS 우회 포함)·Spotify 자격증명 은닉(`COM-005`)을 위해 백엔드 유지가 필요했다.

## 2. 결정
- **`carti-RIBs-Swift` (`TodoModular` µFeature 패턴) 채택**:
  - 공유 Swift 6 패키지(`Shared/`)에 순수 `RIBs` 코어, 도메인(`Core`, Foundation 없음), 데이터(`Data`, `FoundationEssentials` + `HTTPTransport`), 피처 µFeature(`Interface`/`Impl`/`Testing`)를 배치한다.
  - TCA와 구형 RIBs를 제거해 단일 상태·액션 계약(`render(_ state:)` / `handle(_ action:)`)으로 통일한다. 이로써 **Windows에서도 `Shared/`의 핵심 비즈니스·RIB 로직을 `swift build && swift test`로 직접 개발·검증**할 수 있다.
- **iOS 뷰 레이어는 SwiftUI·UIKit 적재적소 혼용**:
  - `carti-RIBs-Swift`가 `RIBsSwiftUI`와 `RIBsUIKit`을 모두 제공하므로 SwiftUI에 일괄 한정하지 않는다.
  - 2D Pan/Zoom 장르 맵이나 고성능 컬렉션 뷰처럼 UIKit이 유리한 화면은 `RIBsUIKit`(및 기존 재사용 뷰 이식)을, 일반 폼·시트·카드는 `RIBsSwiftUI`를 사용한다.
- **멀티플랫폼 구조 선반영 · iOS 1차 완성**:
  - `Shared/` 경계는 처음부터 iOS·Web(`RIBsWeb`)·Android(`RIBsAndroid`) 모두 붙일 수 있게 유지하되, 1차 완제품은 iOS부터 완성한다.
- **`Back/`(Kotlin/Spring Boot) 슬림 유지**:
  - 날씨·무드 관련 코드를 제거하고 ① 2D 장르 맵 ② 세부장르 크레이트·자동 제안 ③ 멀티플랫폼 아카이브 동기화 및 외부 API 자격증명 은닉의 3가지 역할로 집중한다.

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **기존 `MusicSearch/` (UIKit+TCA) 유지 및 부분 수정** | 초기 마이그레이션 비용 없음 | 차트·날씨 제거 및 아카이브 전면 개편과 동시에 UIKit/TCA 혼재 부채를 떠안게 되고, Windows에서 클라이언트 로직 테스트 불가 |
| **iOS 전 화면 SwiftUI 100% 강제** | 뷰 스택 단일화 | 수백 개 세부장르가 놓이는 2D Pan/Zoom 평면 및 기존 UIKit 자산 재사용에서 UIKit(`RIBsUIKit`)이 성능·제어 면에서 유리 |
| **백엔드 완전 제거 (로컬 전용 앱)** | 서버 운영비 0원 | 멀티플랫폼(iOS·Web·Android) 아카이브 동기화, Web의 iTunes CORS 회피, `catalog.db` 기반 세부장르 크레이트 즉시 조회 및 Spotify 자격증명 은닉(`COM-005`)을 해결하기 어려움 |

## 4. 결과 및 트레이드오프
- **얻는 것**: Windows에서도 Swift 6 공유 패키지를 빌드·테스트할 수 있고, UIKit과 SwiftUI의 강점을 화면별로 선택하면서도 Web·Android 확장 경로를 확보한다.
- **감수하는 것**: 기존 `MusicSearch/` 앱 뼈대를 새 `Shared/` + `iOS/` 구조로 이관하는 초기 작업이 필요하며, `Shared/`에서 Apple 전용 프레임워크(Foundation/SwiftData/UIKit) 의존을 엄격히 차단해야 한다.
