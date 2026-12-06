# 2026-12-06 · Shared 모듈 구조를 µFeature × 클린 아키텍처로 전환

> 요약: `Shared/`를 apple-dev `microfeature-clean-architecture` 스킬 구조로 옮겼다. 화면은 `Features/<화면>`, 나머지는 `Core/<계층>/<영역>`으로 나누고, Data가 Infrastructure를 import하지 않도록 DataSource 프로토콜을 Data에 두고 구현을 영역 Infrastructure로 뺐다. 결정은 ADR-0019.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- carti-marketplace를 업데이트하고 새 스킬 `microfeature-clean-architecture`를 확인해 달라는 요청.
- 지금 Shared와의 차이를 보고 "구조 전환 계획" → 6단계 계획 "승인".
- TDD 무결성 훅이 잡은 테스트 이동과 ADR-0019 초안 "둘 다 승인".

## AI 산출물
- `Package.swift`: `Area`(Domain·Data·Infrastructure·Testing)와 `Screen`(µFeature 4타깃)으로 타깃 생성을 나눔
- 공통 모듈: `SharedCommonDomain`, `SharedNetworkInfrastructure`, `SharedBackendInfrastructure`, `SharedTimeInfrastructure`, `SharedNetworkTesting`, `SharedTimeTesting`, `SharedPresentationTesting`
- 영역 Data: `GenreSuggestionRemoteDataSource`, `CrateRemoteDataSource`, `GenreMapRemoteDataSource`, `ITunesRemoteDataSource`(+ `ITunesEntity`, `ITunesRemoteError`), DTO를 public·`Sendable`로
- 영역 Infrastructure: 위 네 프로토콜의 `RemoteDataSourceImpl`
- 테스트: Data Repository 테스트(DataSource 대역), Infrastructure 테스트(전송 스텁), `BackendClientTests`. 104건 → 110건
- ADR-0019, 정책 13개 파일 근거 코드 경로, CHANGELOG

## 사람의 판단
- 레거시 iOS 앱 모듈과 이름이 겹치지 않게 `Shared` 접두어 유지.
- 공용 타입은 `Core/Domain/Common`, RIB 테스트 도우미는 `Features/Common/Testing`.
- COM-008 오류 변환은 Data가 아니라 `BackendClient`에 둔다(스킬과 다른 예외, ADR에 기록).
- `Example` 타깃, Repository 인스턴스 공유, `MusicCatalog` 개명은 이번 범위에서 뺌.

## 검증
- DataSource 프로토콜이 없어 빌드가 실패하는 RED 확인 후 GREEN.
- macOS `swift test`, Linux Docker `swift:6.2` 모두 110건 통과. 아키텍처 린트 위반 0건.
- Data → Infrastructure import 0건, Infrastructure 밖 Foundation import 0건(테스트 제외).

## 검증하지 못한 것
- Tuist 워크스페이스에서 Shared 제품을 iOS 앱과 함께 받는 경우. 아직 연결하지 않았다.

## AI의 판단과 정정
- 계획 단계에서 화면 `Testing`에 뷰 대역이 있는 것을 스킬과의 차이로 적었으나, 대상이 모두 자기 Interface 계약이라 스킬과 맞았다. 계획에서 정정했다.
- 계획에서 ADR-0019가 ADR-0016 일부를 대체한다고 적었으나, ADR-0016에는 기존 iOS 구조를 따른다는 내용이 없었다. 새 결정으로 썼다.
- `runCurrent`는 `ManualSleeper`가 써서 Presentation Testing이 아니라 Time Testing에 뒀다.
- TDD 무결성 훅이 기존 Data 테스트 4개 파일의 어설션 삭제를 잡았다. 어설션을 Data·Infrastructure·`BackendClientTests`로 나눠 옮긴 것이라 대응표를 보고하고 승인을 받았다. 대조 중 크레이트 `tracks[0]` 전체 비교가 링크 비교로 약해진 것을 찾아 되돌렸다.

## 근거 링크
- ADR-0019, COM-008, ARC-010, MAP-001, 브랜치 `refactor/shared-microfeature-structure`
