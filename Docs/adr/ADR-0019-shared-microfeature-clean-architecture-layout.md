# [ADR-0019] Shared 모듈 구조를 µFeature × 클린 아키텍처 계층으로 전환

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-12-06 | `Shared` | [COM-008](../policies/COM/COM-008-bff-api-error-response.md) |

---

## 1. 배경
- `Shared/`는 #40에서 기존 iOS 앱 구조(`reference/pre-revamp-structure`)를 따라 `Features/<피처>/Shared/{Domain,Data,Testing}` + 화면 폴더로 나눴다.
- 이 구조에서는 영역 Data(`RepositoryImpl`)가 `SharedInfrastructure`의 `BackendClient`·`HTTPTransport`를 직접 import했다. 요청 생성, JSON 해석, DTO→Entity 변환이 한 클래스에 섞여 Repository 테스트에 전송 스텁이 필요했다.
- Domain·Data 계층이 피처 폴더 안에 흩어져 있어 계층 경계를 폴더와 타깃 이름으로 확인할 수 없었다.
- carti-marketplace apple-dev에 `microfeature-clean-architecture` 스킬(초안)이 추가됐다. 화면은 µFeature로, 나머지는 `Core/<계층>/<영역>`으로 나누고 DataSource 프로토콜을 Data가 선언한다.

## 2. 결정
- `Shared/` 모듈 구조는 `microfeature-clean-architecture` 스킬을 따른다.
  - 화면: `Features/<화면>/{Interface,Sources,Testing,Tests}`. 화면 하나 = µFeature 하나
  - Core: `Core/{Domain,Data,Infrastructure,Testing}/<영역>`. 영역은 Archive, GenreMap, Crate, Search
  - 영역 사이 공용 값 타입(`MusicApp`, `TrackLink`, `CivilDate`, `Timestamp`, `BackendError`, `Sleeper`)은 `Core/Domain/Common`
  - 기술 Infrastructure는 `Core/Infrastructure/{Network,Backend,Time}`
  - 화면 테스트 공용 RIB 도우미는 `Features/Common/Testing`
- 모든 타깃에 `Shared` 접두어를 유지한다(`SharedArchiveDomain`, `SharedFeatureArchive`). 레거시 iOS 앱에 `ArchiveDomain`, `FeatureArchiveFolder` 같은 같은 이름의 모듈이 있다.
- DataSource 프로토콜과 DTO는 Data에, 구현(`<영역>RemoteDataSourceImpl`)은 `<영역>Infrastructure`에 둔다. Data는 Infrastructure를 import하지 않는다.
- 예외: COM-008 오류 본문(`code`)을 `BackendError`로 바꾸는 일은 Data가 아니라 `BackendClient`(Backend Infrastructure)에서 한다. 모든 영역이 같은 규칙을 쓰고, `BackendError`는 Common Domain 타입이다.
- `Example` 타깃은 멀티플랫폼 패키지에 둘 수 없어 iOS 쪽에서 만든다.

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **기존 구조 유지** (`Features/<피처>/Shared/…`) | 이동 비용 없음. 기존 iOS 앱과 폴더 모양이 같음 | Data → Infrastructure 의존이 남음. 계층 경계가 피처 폴더마다 흩어짐 |
| **스킬 이름 그대로** (`ArchiveDomain`, `FeatureArchive`) | 스킬 문서와 이름이 같음 | 레거시 iOS 앱 모듈과 이름이 겹쳐 Tuist 워크스페이스에서 함께 쓸 수 없음 |
| **스킬 구조 + `Shared` 접두어 (채택)** | 계층·영역이 폴더와 이름에 드러남. Repository 테스트가 전송 없이 DataSource 대역만 씀 | 타깃 수가 늘어남. 스킬이 아직 초안이라 확정 때 다시 맞춰야 할 수 있음 |

## 4. 트레이드오프
| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | Data가 Infrastructure를 모름. DTO→Entity 변환과 요청·디코딩이 나뉘어 각각 따로 테스트됨. 새 코드 위치를 스킬 8절 표로 정할 수 있음 |
| **감수하는 것** | 정책 근거 코드 경로 일괄 수정. Data DTO가 public이 됨. 레거시 iOS 앱 폴더 모양과 달라져 원본 코드를 옮길 때 경로를 바꿔 읽어야 함 |
