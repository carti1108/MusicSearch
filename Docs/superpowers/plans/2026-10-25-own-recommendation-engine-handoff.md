# 인수인계: 자체 추천 엔진 (#14)

새 세션에서 이 메모 → 최신 실행 계획 순서로 읽고 시작한다.

- **🌟 최신 실행 계획 (Discogs 폐기 → iTunes 정식 음원 수집 + AI 정밀 장르·사운드 결·연결망 사전 구축)**: `Docs/superpowers/plans/2026-10-26-itunes-curated-catalog-and-vibe-graph-plan.md`
- 시뮬 확인 및 iOS 디깅 전환(#7) 계획: `Docs/superpowers/plans/2026-10-26-sim-findings-refactor-plan.md` (Part B)
- 기존 스펙: `Docs/superpowers/specs/2026-10-25-own-recommendation-engine-design.md`
- 학습 가이드 (완료): `Docs/superpowers/specs/2026-10-26-own-recommendation-engine-learning-guide.md`

## 현재 상태 (2026-10-26 밤 업데이트)

- 브랜치 `feat/own-recommendation-engine` (main에서 분기, upstream 없음, **push 안 함**).
- Discogs 덤프 적재(`ADR-0011`)를 시도했으나 미발매곡·부록·오타 유입과 거친 앨범 단위 장르로 인한 추천 개연성 한계를 확인했다.
- **🔥 최종 방향 결정 (2026-10-26 밤 사용자 결정)**:
  1. **Discogs 덤프 방식은 폐기**하고 관련 파서·정규식 코드(`DiscogsDumpReader`, `ImportCatalogUseCase`, `TrackTitleRules`, `ReleaseRules` 등)를 제거한다.
  2. **곡(Track) 목록은 iTunes Search API(아티스트별 `us`/`kr`/`jp` 스토어 지정) + Apple 차트 RSS**로 정식 스트리밍 음원만 깔끔하게 수집한다(수집 시 느린 MusicBrainz 곡별 호출은 제거 → 전체 약 35~40분 소요).
  3. **추천 지능(장르·사운드 결 `vibe:*`·유사 아티스트 연결망 `related`·날씨×기온 복합 무드)** 은 AI로 정밀 설계한 사전(`seed-artists.json`, `genre-taxonomy.json`, `genre-mood.json`, `weather-mood.json`)으로 구축해 개연성과 넓은 스펙트럼을 동시에 잡는다.
  4. 다음 클로드 세션에서는 **`Docs/superpowers/plans/2026-10-26-itunes-curated-catalog-and-vibe-graph-plan.md`** 의 **Task 1 ~ Task 6** 순서로 바로 진행하면 된다.

## 알아 둘 사실

- Windows에서 `./gradlew`는 `export JAVA_HOME=~/.jdks/corretto-21.0.12.1`가 필요하다. 백엔드 테스트는 Claude가 돌려도 된다(사용자 확인). iOS 빌드·테스트는 사용자가 한다.
- 서버를 끌 때 `taskkill /IM java.exe`를 쓰지 않는다(모든 Java 프로세스가 꺼진다). 포트로 PID를 찾아 끈다.
- 긴 heredoc을 Bash 도구가 파싱하지 못하는 일이 있었다. 긴 스크립트는 파일로 쓰고 실행한다.
