# 2026-12-06 · 장르 맵·크레이트 화면 RIB 로직 (#41-c1)

> 요약: 2D 장르 맵 화면(`GenreMap`)과 세부장르 크레이트 화면(`GenreCrate`)을 Shared RIB으로 만들었다. 세부장르를 탭하면 내 영역·미개척 시트가 뜨고, 미개척 시트에서 크레이트를 자식으로 붙인다. 크레이트의 "아카이브하기"는 리스너로 올라가고, 기록 화면은 세부장르를 미리 채운 새 기록으로 열 수 있게 했다.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- 41-c를 41-c1(장르 맵·크레이트)과 41-c2(Root 조립)로 나누는 계획 승인("승인"). 결정 3건은 추천안대로: 크레이트에서 세부장르와 작품 정보를 함께 미리 채움, 로딩 실패는 임시 문구와 다시 시도(OQ 등록), 30초 청음·외부 앱 열기 제외.

## AI 산출물
- `SharedCommonDomain`: `MusicAppPreference` 포트(SET-002, 플랫폼 구현)
- `SharedCrateDomain`: `FetchGenreCrateUseCase` + `Impl`
- `SharedGenreMapDomain`: `GenreMapSnapshot`(판정 결과 + 근거 항목), `FetchGenreMapSnapshotUseCase` + `Impl`
- 화면 `Features/GenreCrate`: Builder, Interactor(목록, 0건 안내, 실패·다시 시도, 아카이브하기)
- 화면 `Features/GenreMap`: Builder, Router(크레이트를 `crate` 슬롯에), Interactor(보기 범위, 0건 안내, 시트, 저장 뒤 재판정), 시트 타입
- 기록 화면: `build(listener:editing:)`를 `build(listener:start:)`로 바꾸고 `ArchiveEditorStart`(`new`/`edit`/`prefilled`) 추가
- 대역: `StubMusicAppPreference`, `FakeCrateRepository` 요청 기록, `FakeGenreCrateBuilder`, 두 화면의 가짜 뷰·팩토리·리스너·의존성
- 테스트 31건(도메인 5, 기록 화면 1, 크레이트 8, 장르 맵 17). 145건 → 176건
- MAP-001·002 근거 코드·검증 방법·비고·이력, OQ-MAP-001, CHANGELOG

## 사람의 판단
- 41-c를 둘로 나눔. Root 조립은 플랫폼 포트 묶음 설계가 따로 필요하다.
- 크레이트에서 작품 정보까지 미리 채우기로 함(정책 본문은 세부장르만).

## 검증
- 도메인·화면 모두 RED(타입·타깃 없음으로 빌드 실패) 후 GREEN.
- macOS `swift test`, Linux Docker `swift:6.2` 모두 176건 통과. 아키텍처 린트 위반 0건.

## 검증하지 못한 것
- 실제 크레이트 API와 장르 맵 API. 대역으로만 확인했다.
- 크레이트 → 기록 화면 열기, 아카이브 필터 이동, 기록 저장 뒤 지도 화면에 `appeared`가 다시 오는지. Root 조립(41-c2)과 플랫폼 뷰에서 확인한다.

## AI의 판단과 정정
- 계획에서 `FetchGenreMapTiersUseCase`라 했던 유스케이스는 시트에 기준점·메모가 필요해 항목까지 돌려주는 `FetchGenreMapSnapshotUseCase`로 만들었다.
- 시트 해석(기준점 전부, 메모가 있는 가장 최근 항목, 공유 계보 = 내 영역 장르와 함께 가진 계보)은 MAP-001 비고에 적었다.
- 크레이트 0건은 다시 시도해도 같으므로 다시 시도 버튼을 숨겼다.

## 근거 링크
- 이슈 #41, MAP-001, MAP-002, SET-002, 브랜치 `feat/genre-map`
