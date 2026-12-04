# 2026-12-04 · 외부 API 클라이언트: 백엔드, 음악 카탈로그(iTunes), 맵 폴백 (#40)

> 요약: `Shared/Core`에 포트(`GenreBackend`, `MusicCatalog`, `GenreMapCache`)와 맵 로더를, `Shared/Data`에 백엔드 클라이언트와 iTunes 구현을 만들었다. iTunes `kr` 스토어가 항상 0건인 것을 실측해 ARC-010 국가 규칙을 고쳤다. macOS·Linux 테스트 54건 통과.

## 사용 도구
- Claude Code (Claude Opus 5.5 → 도중에 Claude Fable 5.2로 전환), Explore 하위 에이전트(haiku, API 계약 조사), web-fetch 하위 에이전트

## 요청
- #40 진행. 도중에 "itunes로 가는데 쉽게 바꿀 수 있도록 추상화해서 구현".

## AI 산출물
아래 이름은 처음 만든 때의 것이다. 지금 구조와 이름은 "사람의 판단"에 적은 재배치 뒤의 것을 따른다.
- Core 포트: `MusicCatalog`(출처에 묶이지 않는 `CatalogTrack`·`CatalogAlbum`·`CatalogID`), `GenreBackend`(`GenreCrate`, `GenreSuggestion`, `MusicApp`, `BackendError`), `GenreMapCache`
- Core `FetchGenreMapUseCase`(처음 이름 `GenreMapLoader`): 서버 → 캐시 → 내장 데이터, 출처 표시. 연결 실패·5xx에서만 폴백
- Data `BackendAPIClient`: 맵·크레이트·장르 제안, COM-008대로 본문 `code`로 오류 분기
- Data `ITunesMusicCatalog`: 곡·앨범 검색 20건, lookup 수록곡, 400 또는 0건이면 US로 1회 재검색
- 직접 만든 퍼센트 인코딩, `#if canImport(FoundationEssentials)` JSON 코덱(Data 모듈만), `CivilDate(isoDate:)`
- `SharedCoreTesting`에 `FakeGenreBackend`, `InMemoryGenreMapCache`, `FakeMusicCatalog`
- ARC-010 개정(국가 규칙), ARC-010·COM-008·MAP-001 구현 근거 코드, CHANGELOG

## 사람의 판단
- AI가 `kr` 스토어 0건을 보고하자 사람이 "지역 후 US 재시도"를 골랐다.
- 사람이 음악 API 자체를 다시 검토하자고 했고(EverySound 사례 확인), iTunes를 유지하되 출처를 바꾸기 쉽게 추상화하라고 지시했다.
- 사람이 `Sources/` 한 폴더에 파일을 늘어놓고 한 파일에 여러 타입을 넣은 구조를 지적했다. 타입마다 파일을 나누고 `Entities`·`Interfaces`·`UseCases`(Core), `Network`·`Backend`·`ITunes`(Data) 폴더로 옮겼다.
- 사람이 계층 먼저(`Core`/`Data`)가 아니라 피처 먼저 나누고 그 안에서 계층을 나누라고 했고, 기존 iOS 앱(`MusicSearch/`) 구조를 기준으로 삼으라고 했다. 타깃을 `SharedDomain`·`SharedInfrastructure`·`SharedTesting`과 피처별 `Shared<피처>Domain`·`Data`·`Testing`(Archive, GenreMap, Crate, Search)으로 나눴다. 포트 `GenreBackend`는 `GenreMapRepository`·`CrateRepository`·`GenreSuggestionRepository`로, `BackendAPIClient`는 공통 `BackendClient`와 피처별 `RepositoryImpl`로 나눴다. 기존 구조는 브랜치 `reference/pre-revamp-structure`(5d4da66)에 남겼다.
- 사람이 유스케이스 규칙을 정했다: 프로토콜 + `Impl`, 구현체의 공개 메서드는 `execute` 하나. `ArchiveFolders`, `GenreMapLoader`, `GenreMapTiers.classify`를 `FetchSmartFoldersUseCase`, `FetchFolderContentsUseCase`, `FetchGenreMapUseCase`, `ClassifyGenreMapUseCase`로 바꿨다. 폴더 유스케이스는 항목을 인자로 받지 않고 `ArchiveRepository`에서 읽는다.

## 검증
- RED(타입 없음 컴파일 실패) 후 GREEN. macOS `swift test` 54건, Linux Docker `swift:6.2` 54건 통과.
- 폴더 재배치 뒤 같은 54건을 macOS·Linux에서 다시 통과시켰다. 코드 변경은 DTO 접근 수준(`private` → internal)뿐이다.
- 타깃 분리 뒤에도 54건 통과(macOS·Linux), 아키텍처 린트 위반 0건. `BackendAPIClientTests`는 피처별 `RepositoryImplTests` 셋으로 나뉘었고 기대값은 그대로다.
- 유스케이스 전환은 테스트 호출부를 먼저 고쳐 컴파일 실패를 확인한 뒤 구현했다. 54건 통과(macOS·Linux). 기대값은 그대로이고, 폴더 내용 어설션 2줄은 호출식만 `try await useCase(items).execute(folder:)`로 바뀌었다.
- iTunes 실제 호출로 확인: `kr`은 200·0건(아이유, radiohead / 곡·앨범), `us`·`jp`는 결과 있음, 없는 국가 코드는 400, lookup 응답은 `collection` 1건 + `track` 목록.

## 검증하지 못한 것
- 클라이언트를 실제 서버·iTunes에 붙인 통합 호출은 플랫폼 전송 구현(#43)이 생긴 뒤 확인한다.
- US 스토어에 한국 음원이 얼마나 빠져 있는지는 측정하지 않았다.
- EverySound의 구현 방식은 공개 정보가 없어 Apple Music(MusicKit) 사용을 추정만 했다.

## AI의 오류와 정정
- ADR-0018과 ARC-010을 쓸 때 `kr` 스토어 동작을 확인하지 않고 "미지원이면 US"로 정했다. 백엔드 REC-001에 이미 같은 제약이 적혀 있었다. #40 조사에서 실측해 정책을 고쳤다.
- 계획에서는 "iTunes 실패 시 0건 상태를 돌려준다"고 했지만, 오류를 삼키지 않도록 `MusicCatalogError`를 던지게 했다. 0건 문구 표시는 피처(#41)에서 한다.
- #37~#40에서 계층 폴더 없이 평평한 구조로 만들었다. 사람의 지적을 받고 고쳤다.
- 유스케이스를 프로토콜 없이 메서드 여러 개짜리 타입으로 만들었다. 사람의 지적을 받고 고쳤다.

## 근거 링크
- 이슈 #40, ADR-0018, ARC-010, COM-008, MAP-001, 브랜치 `feat/api-clients`
