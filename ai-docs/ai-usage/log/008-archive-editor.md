# 2026-12-06 · 아카이브 기록 화면 RIB 로직 (#41-b2)

> 요약: 기존 iOS의 기록 시트(`AddArchiveFeature`)를 Shared의 `ArchiveEditor` RIB으로 옮겼다. 검색 화면을 자식으로 붙이고, 곡·앨범을 고르면 값을 채운 뒤 서버 장르 제안을 칩으로 넣는다. 앨범은 수록곡을 하이라이트 후보로 보인다. 입력 검증은 도메인 `ArchiveItemDraft`로 옮겼다.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- 41-b2 계획 승인("승인"). 결정 4건은 추천안대로: 제목·아티스트 빈 값이면 저장 비활성, 장르 제안 실패는 조용히 빈 칩, 커스텀 태그 편집·커버 5MB 검사 제외.

## AI 산출물
- `SharedArchiveDomain`: `ArchiveItemDraft`(ARC-002 기본값, `canSave`, `validate()`, `setRating`), `ArchiveDraftError`, `SaveArchiveItemUseCase`·`SuggestGenresUseCase` + `Impl`, `ArchiveItemIDGenerator`, `ArchiveCalendar`에 `now()`·`startOfDay(_:)` 추가
- `SharedSearchDomain`: `FetchAlbumTracksUseCase` + `Impl`
- 화면 `Features/ArchiveEditor`: Builder, Router(검색 화면을 `search` 슬롯에), Interactor, 알럿·장르 칩·슬롯 타입
- 대역: `SequentialArchiveItemIDGenerator`, `FixedOffsetArchiveCalendar` 확장, `FakeSearchBuilder`(검색 화면 Testing), 기록 화면 가짜 뷰·팩토리·리스너·의존성
- `Package.swift`: 화면이 다른 영역 Domain과 자식 화면 Interface를 의존하도록 `Screen`에 의존 목록 추가
- 테스트 35건(도메인 14, 화면 21). 110건 → 145건
- ARC-001·002·004·015·019 근거 코드·검증 방법·비고·이력, CHANGELOG

## 사람의 판단
- 정책(ARC-001)대로 제목·아티스트가 비면 저장 비활성. 기존 코드는 막지 않았다.
- 태그 편집, 커버 이미지 검사, 원터치 보관, 메인 화면에 붙이는 조립은 범위에서 뺌.

## 검증
- 도메인·화면 모두 RED(타입 없음으로 빌드 실패) 후 GREEN.
- macOS `swift test`, Linux Docker `swift:6.2` 모두 145건 통과. 아키텍처 린트 위반 0건. Infrastructure 밖 Foundation import 0건.

## 검증하지 못한 것
- 실제 iTunes 수록곡 조회와 서버 장르 제안. 대역으로만 확인했다.
- 메인 → 기록 화면 이동과 저장 뒤 목록 갱신. Root 조립(41-c)에서 붙인다.

## AI의 판단과 정정
- 기존 코드는 장르를 13종 프리셋에서 로컬로 골랐다. ARC-015대로 서버 제안을 칩으로 넣고, 추가 후보는 장르 맵 세부장르 이름으로 찾게 했다.
- 저장 실패 문구('저장 실패' / '저장 중 문제가 발생했습니다.')는 ARC-014에 없어 기존 코드 문구에서 오류 설명을 뺀 형태로 썼다. ARC-001 비고에 적었다.
- 장르 제안 실패 시 무알럿, 평가 3요소 이름 불일치(ARC-002), Spotify 문구(ARC-004)는 정책 비고에만 적고 본문은 고치지 않았다.
- iTunes 응답에 싱글·EP 구분이 없어 앨범 유형은 기본값 `정규`만 둔다.

## 근거 링크
- 이슈 #41, ARC-001, ARC-002, ARC-004, ARC-014, ARC-015, ARC-019, 브랜치 `feat/archive-editor`
