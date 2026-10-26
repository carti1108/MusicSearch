# 인수인계: 자체 추천 엔진 (#14)

새 세션에서 이 메모 → 스펙 → 계획 순서로 읽고 시작한다.

- 스펙: `Docs/superpowers/specs/2026-10-25-own-recommendation-engine-design.md`
- 계획: `Docs/superpowers/plans/2026-10-25-own-recommendation-engine.md` (Task 0~16)
- 표 검토 문서: `Docs/superpowers/specs/2026-10-25-recommendation-tables-review.md`
- 학습 가이드 (완료): `Docs/superpowers/specs/2026-10-26-own-recommendation-engine-learning-guide.md`
- **🌟 새 적재 계획 (Discogs 덤프 일괄 적재 & 커스텀 DB 전환)**: `Docs/superpowers/plans/2026-10-26-discogs-bulk-import-and-custom-db-plan.md`
- **🔎 최신 (시뮬 확인 결과, 다음 작업)**: `Docs/superpowers/plans/2026-10-26-simulator-check-findings-handoff.md` — 이미지 누락(백엔드) → 디깅 iOS 전환(#7)

## 현재 상태 (2026-10-26 업데이트)

- 브랜치 `feat/own-recommendation-engine` (main에서 분기, upstream 없음, **push 안 함**).
- Task 0~14 완료, Task 15는 Step 1~3(표 초안·형식 확인·커밋 `e20fce9`)까지 완료.
- 학습 문서(`2026-10-26-own-recommendation-engine-learning-guide.md`) 작성 및 설명 완료.
- **🔥 핵심 방향 변경 (2026-10-26 사용자 결정)**:
  - 기존처럼 외부 API(iTunes + MusicBrainz 초당 1회)를 수십 시간 호출해 적재하지 않고, **Discogs 공개 데이터(`CC0`)를 우리 DB(`catalog.db`)에 일괄 적재(Bulk Import)한 뒤 우리가 직접 커스텀해서 키우는 방식**으로 전환한다.
  - 다음 클로드 세션에서는 **`Docs/superpowers/plans/2026-10-26-discogs-bulk-import-and-custom-db-plan.md`** 의 Task A ~ Task D 순서로 바로 진행하면 된다.

## 다음 세션: 학습 문서 만들기

사용자는 Swift/iOS 개발자이고 Kotlin·Spring을 모른다. 문법보다 **흐름과 개념**을 먼저 이해시키는 것이 목표다. 표 승인과 초기 적재 판단에 필요해서다.

문서 하나에 아래 네 가지를 Swift 비유와 다이어그램, 실제 파일 경로를 붙여 정리한다.
1. 요청 하나의 흐름: `GET /api/v1/curation/similar` → `SimilarTracksController` → `FindSimilarTracksUseCase` → `CatalogSimilarTrackRecommender` → 스냅샷·점수·선택 → Spotify 보강 → Redis 캐시 → 응답. 날씨 경로(`CurateMusicForWeatherUseCase` → `CatalogWeatherRecommender`)도 같이.
2. 추천 계산을 숫자 예시로: 장르 벡터(세부장르 1.0 + `cat:대분류` 0.5), 무드 벡터(대분류 무드 평균, 예외 덮어쓰기), 코사인, `유사도 × (1 − 0.35 × 인기도)`, 상위 100곡 가중 무작위 + 아티스트당 2곡. 날씨 무드 = 상태 + 기온 + 시간대.
3. 수집: Apple 차트 RSS·iTunes Search → 같은 곡 병합(ISRC, 정규화 키) → MusicBrainz 녹음 장르(초당 1회) → Apple 장르 대체 → SQLite → 메모리 스냅샷 교체. 중단 후 이어서 하는 원리(장르 빈 곡만 다시 조회).
4. Swift 대응표: Gradle 모듈↔Tuist 모듈, `interface`↔`protocol`, 어댑터↔구현체, `@Bean` 조립↔RIBs Component, `data class`↔`struct`, `RestClient`↔`URLSession`, JUnit+가짜 객체↔Swift Testing+Mock.

사용자는 파일 경로가 깊다고 느낀다(`src/main/kotlin/com/musicsearch/back/...`). 표준 구조이고 IntelliJ "Compact Middle Packages"로 접어 보면 된다고 안내했다. 폴더를 줄이는 리팩터링은 이 브랜치 머지 뒤 별도 브랜치에서 한다.

## 학습 뒤 남은 작업

1. **Task 15 Step 4**: 표·시드 아티스트 검토, 수정 반영, 승인.
   - 알릴 점: 시드 아티스트는 822명(계획 약 1,000명), 해외 70%(하한). 한국·일본 아티스트는 iTunes `us` 스토어 로마자 표기와 다르면 곡이 안 들어온다(적재 뒤 확인).
   - 표 생성 스크립트는 지난 세션 스크래치 폴더에 있었고 사라질 수 있다. 수정은 JSON을 직접 고치고 검토 문서도 같이 고친다.
2. **Task 15 Step 5**: 초기 적재는 사용자가 실행한다(아티스트당 10곡, 약 8천 곡, 약 10시간, 중단 후 재실행하면 이어서 진행). 상태를 폴링하지 않는다.
   ```
   cd Back
   ./gradlew :app:bootRun --args='--recommendation.refresh.run-once=true --spring.main.web-application-type=none'
   ```
   적재 뒤 장르 빈도 상위 300개 중 대분류에 닿지 않은 것을 `genre-taxonomy.json`에 보충하고 다시 확인받는다.
3. **Task 16**: 전환과 Last.fm 제거(계획 그대로). 추가로 할 것:
   - COM-008 개정(승인 필요): `INVALID_REQUEST` 원인에 디깅 시드 누락·공백·200자 초과.
   - 정책 근거 갱신: REC-001·WTR-004/005/006/010·DIG-001의 "구현 중" 칸을 실제 파일·테스트로, "전환 후 적용" 비고 삭제.
   - 전체 `./gradlew test`는 한 번만. Redis 통합 테스트(`CurationCacheIntegrationTests`)는 Docker Desktop을 켜야 돈다(지금까지 꺼져 있어 건너뜀).
   - `gh issue edit 14`, #7 코멘트는 사용자 확인 뒤.
4. 마지막 브랜치 전체 리뷰(sonnet), AI 활용 기록(`Back/ai-docs/ai-usage/log/`, `project-docs:ai-usage` 스킬), PR은 요청 시.

## 이번 세션에서 바뀐 결정 (다시 묻지 않는다)

- **아티스트 장르는 쓰지 않는다.** 같은 아티스트라도 곡마다 장르가 다르다. 곡 장르 순서: 직접 지정(`track-genres.json`) → MusicBrainz 녹음 장르 → Apple 장르. 직접 지정은 DB에 쓰지 않고 스냅샷에서 덮어쓴다(REC-001 개정 `63b5516`).
- 디깅 시드 해석: 카탈로그 일치 곡 → 직접 지정 → MusicBrainz 곡 장르 실시간 조회(재시도 없음) → 실패.
- MusicBrainz WS/2는 장르 상하위 관계를 주지 않는다(2026-10-26 확인). 대분류는 `genre-taxonomy.json` 수동 매핑만 쓴다. `parentGenres`는 빈 집합.
- **초기 카탈로그는 iTunes 아티스트당 10곡(약 8천 곡)으로 시작**한다. 동작을 확인한 뒤 `recommendation.apple.per-artist`를 올려 확장한다(REC-001 개정).
- 새 ADR 번호는 ADR-0010(0009는 이미 사용 중).

## 알아 둘 사실

- Windows에서 `./gradlew`는 `export JAVA_HOME=~/.jdks/corretto-21.0.12.1`가 필요하다. 백엔드 테스트는 Claude가 돌려도 된다(사용자 확인). iOS 빌드·테스트는 사용자가 한다.
- 실측: MusicBrainz 검색은 공통 타임아웃 3초를 자주 넘겨 읽기 타임아웃을 10초로 따로 뒀다. 곡당 약 4초 → 8천 곡 약 10시간(5만 곡이면 약 2일).
- 실측: MusicBrainz 검색은 같은 곡의 여러 버전을 모두 점수 100으로 돌려줘, 장르가 빈 버전이 골라질 수 있다. 빈 곡은 Apple 장르로 채워지고, 필요한 곡은 직접 지정 파일로 보완한다.
- 5만 곡 가상 데이터 측정: 날씨 25ms, 디깅 35ms(목표 50ms).
- 서버를 끌 때 `taskkill /IM java.exe`를 쓰지 않는다(모든 Java 프로세스가 꺼진다). 포트로 PID를 찾아 끈다.
- MusicBrainz User-Agent 연락처는 저장소 주소를 쓴다. 사용자 이메일을 외부로 보내지 않는다.
- 긴 heredoc을 Bash 도구가 파싱하지 못하는 일이 있었다. 긴 스크립트는 파일로 쓰고 실행한다.
