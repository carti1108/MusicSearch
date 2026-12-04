# 2026-12-04 · 카탈로그 앨범 컬럼 무손실 추가 (#24)

> 요약: 카탈로그 곡에 `albumId`·`albumTitle`을 더하고, 구버전 SQLite DB는 기동 시 빠진 컬럼만 `ALTER TABLE`로 추가한다. iTunes 수집기가 `collectionId`·`collectionName`을 받아 저장한다.

## 사용 도구
- Claude Code (Claude Opus 5.5), 스킬: `policy-manager`

## 요청
- 이슈 #24 진행. 크레이트(Unit 04)가 쓸 앨범 정보를 카탈로그에 데이터 손실 없이 추가.

## AI 산출물
- 도메인: `CatalogTrack`·`SourcedTrack`에 `albumId`·`albumTitle`(기본 null). `RefreshCatalogUseCase`는 새 곡이면 받은 앨범을, 기존 곡이면 비어 있을 때만 채운다(id·제목 한 쌍)
- SQLite: 새 스키마에 `album_id`·`album_title`, 기동 시 `PRAGMA table_info`로 빠진 컬럼만 `ALTER TABLE ADD COLUMN`, upsert·읽기 반영
- iTunes: `ITunesSearchResponse.Result`에 `collectionId`·`collectionName`, 수집기가 앨범 id(숫자 문자열)·제목으로 매핑
- 테스트 4건: 구버전 DB 마이그레이션(두 번 열기 포함), 앨범 저장·읽기, 앨범 병합 규칙, iTunes 앨범 매핑
- 정책: REC-001 '같은 곡 판정'에 앨범 규칙, CHANGELOG

## 사람의 판단
- 같은 곡의 앨범이 이미 있으면 처음 값을 유지하기로 했다(ISRC·발매일과 같은 규칙).

## 검증
- 새 테스트가 필드가 없어 컴파일 실패하는 것을 확인한 뒤(RED) 구현해 통과시켰다(GREEN).
- `./gradlew :domain:test :infrastructure:test` 통과, 이어서 전체 `./gradlew test` 통과.

## 검증하지 못한 것
- 실제 로컬 `catalog.db`로 기동해 보지는 않았다. 이미 저장된 곡은 다시 수집해야 앨범 값이 채워진다.

## AI의 오류와 정정
- 이슈에 적힌 `ITunesArtistTrackSourceTests`는 없는 파일이라 iTunes 수집기를 테스트하는 `AppleTrackSourcesTests`에 추가했다.

## 근거 링크
- Issue #24, 브랜치 `feat/album-catalog-columns`
