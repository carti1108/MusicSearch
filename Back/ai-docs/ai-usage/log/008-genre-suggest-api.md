# 2026-12-04 · 세부장르 자동 제안 API (#26)

> 요약: `POST /api/v1/genres/suggest`를 만들었다. 카탈로그(곡 → 앨범) → 직접 지정 표 → 가수 사전 → iTunes 순으로 장르를 찾고, 장르 사전에 있는 세부장르가 나온 첫 단계의 결과를 돌려준다. Phase 1 백엔드 전체 테스트 265건 통과.

## 사용 도구
- Claude Code (Claude Opus 5.5), 스킬: `policy-manager`

## 요청
- 이슈 #26 진행. 4단계 해석으로 세부장르 제안, 미일치 시 200 + 빈 목록, Phase 1 전체 검증.

## AI 산출물
- 도메인: `SuggestTrackGenresUseCase`(입력 검증, ①~④ 단계, 사전 세부장르 0개면 다음 단계, iTunes 실패·빈 카탈로그는 다음 단계/빈 목록), `CatalogSnapshot.findAllByAlbumKey`(앨범 제목+가수 색인)
- API: `GenreSuggestController`(본문 `{title, artist}`, 응답 `{suggestedGenres: [{id, displayName, categoryId}]}`), `HttpMessageNotReadableException`을 400으로 매핑(전에는 500)
- 조립: iTunes 장르 조회를 `GenreSource` 빈으로 꺼내 디깅과 제안이 같이 쓰게 함, `suggestTrackGenresUseCase` 빈
- 테스트 11건: 도메인 8, API 3, 조립 테스트에 빈 확인 1줄
- 정책: REC-001-E 구체화, COM-008 `INVALID_REQUEST` 조건, REC-001 근거 코드, CHANGELOG

## 사람의 판단
- iTunes 조회 실패는 502가 아니라 200 + 빈 목록으로 하기로 했다(제안은 보조 기능).
- 단계의 장르가 전부 사전 밖이면 다음 단계로 넘어가기로 했다(디깅 시드 해석은 그대로).
- 앨범 아카이브는 요청 형식을 바꾸지 않고 카탈로그에서 곡 → 앨범 순으로 맞추기로 했다.

## 검증
- 도메인·API 테스트를 먼저 써서 컴파일 실패(RED)를 확인한 뒤 구현해 통과시켰다(GREEN).
- `./gradlew test`: 265건, 실패 0.

## 검증하지 못한 것
- 실제 서버로 호출하지 않았다. 앨범 매칭은 재수집 전 카탈로그에 앨범 값이 없어 실제로는 2~4단계로 넘어갈 수 있다.

## AI의 오류와 정정
- 없음.

## 근거 링크
- Issue #26, 브랜치 `feat/genre-suggest`
