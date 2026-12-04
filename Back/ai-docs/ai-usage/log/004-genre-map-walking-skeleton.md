# 2026-12-04 · 2D 장르 맵 Walking Skeleton (#22)

> 요약: 장르 사전에 계보(`relations`)를 더하고, 장르 그래프·가수 공출현·연결망 유사도를 Classical MDS로 투영해 `GET /api/v1/genres/map`으로 응답하게 했다. 백엔드 전체 테스트 332건 통과(Redis 통합 6건은 건너뜀).

## 사용 도구
- Claude Code (Claude Opus 5.5), 스킬: `policy-manager`

## 요청
- 이슈 #22 진행: 순수 장르 그래프 계약, 결정적 2D MDS 투영기, `GET /api/v1/genres/map`.

## AI 산출물
- domain: `GenreGraph`(`GenreId`, `GenreNode`, 기동 검증), `GenreMapCalculator`(0.40 그래프 / 0.40 공출현 / 0.20 연결망), `ClassicalMds`(거듭제곱법·부호 고정), `GenreMap`, `GetGenreMapUseCase`, `ArtistProfileRegistry.linkedOf`
- infrastructure: `GenreTaxonomyTable.relations`, `toGenreGraph()` (같은 id 병합, 대분류 충돌·사전 밖 키 검증)
- api: `GenreMapController` / app: 빈 조립
- 데이터: `genre-taxonomy.json`에 핵심 씬 계보 54개(`parentIds`, `relatedIds`) 초안
- 테스트: `GenreGraphTests`, `GenreMapCalculatorTests`, `GenreMapApiTests`, `TableAdaptersTests`·`RecommendationWiringTests`·`ArtistProfileRegistryTests` 추가분
- 정책: REC-001-B 수치, MAP-001 구현 근거, CHANGELOG

## 사람의 판단
- AI가 제안한 계획(활성 노드 기준, 장르 id 규칙, 그래프 점수 1.0/0.6/0.3, Jaccard 공출현, 연결망 비율, `neighborIds` 6개, REC-001-B 기록)을 그대로 승인했다.

## 검증
- 각 단계에서 테스트를 먼저 실패시키고(RED) 구현 후 통과시켰다(GREEN).
- `./gradlew test`: 332건, 실패 0, 건너뜀 6(Redis 통합).
- 실제 사전 기준: shoegaze–dream pop이 shoegaze–k-ballad보다, k-pop–k-ballad가 k-pop–post-punk보다 가깝다.

## 검증하지 못한 것
- 계보 54개 초안의 음악적 타당성은 사람이 검토하지 않았다. 지도 모양은 시각적으로 확인하지 않았다.

## AI의 오류와 정정
- 로컬에 기본 Java 런타임이 없어 Homebrew `openjdk@21`을 `JAVA_HOME`으로 지정해 실행했다.
- 기동 실패 테스트에서 사전을 너무 작게 만들어 가수 사전 검증이 먼저 실패했다. 실제 사전을 복사해 계보 하나만 깨뜨리는 방식으로 바꿨다. 이때 JSON 키 중복으로 뒤 항목이 덮어쓰는 것을 발견해, 기존 relations에 없는 키를 사용했다.

## 근거 링크
- Issue #22, 브랜치 `feat/genre-map-skeleton`
