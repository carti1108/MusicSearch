# 자체 추천 엔진 재설계 계획: iTunes 정식 음원 수집 + AI 정밀 장르·사운드 결·연결망 사전 (#14)

> **For Claude / Agentic Workers:**
> 이 문서는 Discogs 덤프 방식(`ADR-0011`)을 폐기하고, **"iTunes 정식 스트리밍 음원 수집(약 35~40분) + AI가 체계화한 정밀 장르·사운드 결(`vibe:`)·유사 아티스트 연결망(`related`)·복합 날씨 무드 사전"** 으로 추천 엔진의 카탈로그와 추천 품질을 완성하는 실행 계획입니다.
> 새 세션에서는 이 문서를 읽고 **Task 1 → Task 6** 순서로 진행합니다. 정책(SSOT) 변경이 코드보다 항상 먼저입니다(AGENTS.md §2).

---

## 1. 왜 방향을 바꾸는가? (배경 및 사용자 결정)

### Discogs 덤프 방식의 문제점 (폐기 사유)
1. **데이터 오염**: Discogs는 실물 LP·부틀렉·팬미팅 DVD·일본판 보너스 트랙(`Bonus Track for Japan`)·유저 오타(`Garden Dog Barbeceue`)·동명이인 번호(`Air (2)`)가 섞여 있어 정규식으로 막아도 끝이 없고 Spotify 이미지 매칭이 빈번히 실패함.
2. **추천 개연성 부족**: Discogs 태그는 앨범 단위의 거친 장르(`Pop`, `Rock`, `Indie`)뿐이라, 예를 들어 `Mk.gee`를 디깅할 때 사운드 결이 맞닿아 있는 동시대 아티스트(`Dijon`, `mlbuch`, `Jai Paul`)나 80년대 원류(`The Blue Nile`, `Prefab Sprout`)로 이어지지 못하고 아무 인디 팝이나 무작위로 뽑힘.
3. **날씨 추천의 계절감 부족**: `화창(CLEAR) + 2℃` 같은 겨울 맑은 날에 단순 덧셈(`밝음 1.0 + 신남 0.5 + 따뜻 0.6`)만 하다 보니 한여름 댄스 팝 같은 어색한 곡이 섞여 나옴.

### 새로운 아키텍처 **[사용자 결정]**
1. **곡(Track) 목록 출처 = iTunes Search API + Apple 차트 RSS (정식 스트리밍 음원 전용)**
   - iTunes 스토어에 등록된 곡만 수집하므로 **미발매곡·팬미팅 부록·오타가 0%** 이며, Spotify와 공식 곡명이 99% 일치한다.
   - **MusicBrainz 곡별 조회(1.5일 소요)는 수집 파이프라인에서 제거한다.** iTunes는 가수 1명당 API 1회 호출(3초 간격)로 대표곡 30~50곡을 한 번에 주므로, **약 35~50분이면 전체 카탈로그 적재가 끝난다.**
   - 아티스트별 검색 스토어(`us`, `kr`, `jp`)를 지정해 한국·일본 아티스트 곡 누락을 방지한다.
2. **장르·사운드 결·연결망 출처 = AI로 정밀 설계한 음악 사전 (JSON 데이터 파일)**
   - **3단계 장르·질감 체계**: 대분류(21개) → 세부 장르(~300개) → **사운드 결·분위기 태그(`vibe:*`, 50~80개)**
   - **아티스트 프로필 & 연결망 사전 (~1,000명)**: 가수마다 `{ store, genres, vibes, related }`를 정의.
   - **곡별 예외 지정 (`track-genres.json`)**: 같은 가수라도 특정 곡의 장르·결이 다르면 곡 단위로 덮어쓰고, DB에 없는 곡이면 자동 추가한다.
3. **추천 계산 = `(곡 세부장르·사운드 결 유사도 + 무드 유사도) + 아티스트 연결망 가산점`**
   - 아티스트 연결망(`related`)만 보면 같은 가수의 다른 스타일 곡이 섞이고, 장르만 보면 엉뚱한 가수가 섞이므로 **둘을 결합**한다.
   - `Mk.gee`를 넣으면 연결망(`Dijon`, `mlbuch`, `Jai Paul`, `The Blue Nile` 등)과 사운드 결(`vibe:warped-tape`, `vibe:80s-nocturnal`, `sophisti-pop`)을 동시에 타고 **넓은 스펙트럼과 확실한 개연성**을 가진 20곡이 뽑힌다.
4. **날씨 추천 = 날씨 상태 × 기온 구간 × 시간대의 복합 조화 (감쇄 및 가중)**
   - 예: `화창(CLEAR) + 2℃(5℃ 미만)`일 때 추운 날씨에서는 `CLEAR`의 과도한 `energetic(신남)`을 누르고 투명한 겨울 햇살(`bright + dreamy + calm`)과 포근한 온기(`warm + calm + romantic`)가 조화롭게 뽑히도록 규칙을 개선한다.

---

## 2. 데이터 사전 상세 설계

### 2.1 3단계 장르·사운드 결 사전 (`genre-taxonomy.json` & `genre-mood.json`)

기존 21개 대분류와 세부 장르에 더해, **장르와 시대를 가로질러 개연성의 다리(Bridge)를 놓아주는 `vibe:` 태그(50~80개)** 를 `genre-taxonomy.json`(대분류 매핑)과 `genre-mood.json`(`overrides` 무드 벡터)에 추가한다.

- **대표 `vibe:` 태그 예시**:
  - **질감/프로덕션 결**:
    - `vibe:warped-tape` (뭉개진 테이프·로파이 컴프레션·바리톤 기타 질감 → `Mk.gee`, `Dijon`, `mlbuch`, `Jai Paul`, `Nourished by Time`)
    - `vibe:80s-nocturnal` (안개 낀 80년대 밤공기·코러스 기타/신스 → `The Blue Nile`, `Prefab Sprout`, `Mk.gee`, `Blood Orange`, `Prince`)
    - `vibe:bedroom-experimental` (변칙적인 베드룸/콜라주 프로덕션 → `Choker`, `Saya Gray`, `Vegyn`, `Bon Iver`, `Frank Ocean`)
    - `vibe:shimmering-chorus` (찰랑거리는 코러스/리버브 기타 → `Alvvays`, `Real Estate`, `Beach Fossils`, `The Smiths`, `Cocteau Twins`)
    - `vibe:warm-analog` (따뜻한 진공관·테이프·어쿠스틱 온기 → `Khruangbin`, `Men I Trust`, `Faye Webster`, `Norah Jones`, `잔나비`, `검정치마`)
    - `vibe:groovy-bassline` (베이스라인 주도 그루브 → `Vulfpeck`, `Tom Misch`, `Kaytranada`, `Thundercat`, `Silk Sonic`, `Daft Punk`)
    - `vibe:acoustic-intimate` (방 안에서 속삭이는 듯한 어쿠스틱/피아노 → `Elliott Smith`, `Nick Drake`, `Sufjan Stevens`, `Phoebe Bridgers`, `Iron & Wine`)
    - `vibe:cinematic-chamber` (현악·관악이 어우러진 시네마틱/챔버 → `Fleet Foxes`, `Weyes Blood`, `Black Country, New Road`, `Ryuichi Sakamoto`, `Joe Hisaishi`)
  - **계절·시간·날씨 결**:
    - `vibe:crisp-winter` (차갑고 투명한 겨울 공기)
    - `vibe:rainy-night` (비 내리는 밤·새벽의 고독)
    - `vibe:sunlit-breeze` (산뜻한 봄/가을 낮 산책)
    - `vibe:midsummer-heat` (청량하거나 뜨거운 한여름 에너지)
    - `vibe:late-night-drive` (도시 야간 드라이브)

### 2.2 아티스트 프로필 & 연결망 사전 (`seed-artists.json`)

기존 단순 문자열 배열 대신, 아티스트별 프로필 객체 목록으로 구조를 확장한다:

```json
{
  "artists": [
    {
      "name": "Mk.gee",
      "store": "us",
      "genres": ["alternative r&b", "indie pop", "sophisti-pop", "hypnagogic pop"],
      "vibes": ["vibe:warped-tape", "vibe:80s-nocturnal"],
      "related": ["Dijon", "mlbuch", "Jai Paul", "Bon Iver", "Blood Orange", "The Blue Nile", "Choker"]
    },
    {
      "name": "The Blue Nile",
      "store": "us",
      "genres": ["sophisti-pop", "synth-pop", "art pop"],
      "vibes": ["vibe:80s-nocturnal", "vibe:rainy-night"],
      "related": ["Prefab Sprout", "Talk Talk", "Mk.gee", "Blood Orange", "Sade"]
    },
    {
      "name": "검정치마",
      "store": "kr",
      "genres": ["indie rock", "dream pop", "synth-pop"],
      "vibes": ["vibe:80s-nocturnal", "vibe:warm-analog"],
      "related": ["잔나비", "혁오", "백예린", "Cigarettes After Sex", "Beach House"]
    }
  ]
}
```

- **구축 방법 (15개 음악 씬별 분할 생성으로 품질 보장)**:
  한 번에 1,000명을 뭉뚱그려 생성하지 않고 아래 **15개 음악 씬(클러스터)** 단위로 50~80명씩 정밀하게 작성·검증하여 합친다(총 850~1,000명, 해외 70% 이상):
  1. 얼터너티브 R&B / 로파이 / 실험적 인디 (`Mk.gee`, `Dijon`, `mlbuch`, `Jai Paul`, `Choker`, `Nourished by Time`, `Saya Gray`, `Vegyn`, `Frank Ocean`, `Blood Orange`, `Steve Lacy` 등)
  2. 80s Sophisti-pop / 뉴웨이브 / 포스트펑크 (`The Blue Nile`, `Prefab Sprout`, `Talk Talk`, `The Cure`, `New Order`, `The Smiths`, `Joy Division`, `Depeche Mode`, `Cocteau Twins` 등)
  3. 드림팝 / 슈게이즈 / 베드룸 팝 (`Beach House`, `Slowdive`, `My Bloody Valentine`, `Mazzy Star`, `Alvvays`, `Cigarettes After Sex`, `Clairo`, `Men I Trust`, `Mac DeMarco`, `Faye Webster` 등)
  4. 모던 인디 록 / 얼터너티브 (`Radiohead`, `Arctic Monkeys`, `The Strokes`, `Tame Impala`, `Vampire Weekend`, `The National`, `Big Thief`, `Mitski`, `Japanese Breakfast`, `Phoebe Bridgers`, `Fontaines D.C.` 등)
  5. 어쿠스틱 포크 / 챔버 팝 / 싱어송라이터 (`Bon Iver`, `Fleet Foxes`, `Sufjan Stevens`, `Elliott Smith`, `Nick Drake`, `José González`, `Kings of Convenience`, `Iron & Wine`, `Weyes Blood`, `Hozier` 등)
  6. 재즈 / 보사노바 / 모던 재즈 (`Bill Evans`, `Chet Baker`, `Miles Davis`, `John Coltrane`, `Stan Getz`, `João Gilberto`, `Norah Jones`, `BADBADNOTGOOD`, `GoGo Penguin`, `Kamasi Washington`, `Robert Glasper`, `Laufey` 등)
  7. 일렉트로닉 / IDM / 하우스 / UK 베이스 (`Daft Punk`, `Aphex Twin`, `Boards of Canada`, `Burial`, `Four Tet`, `Fred again..`, `Jamie xx`, `Kaytranada`, `Bonobo`, `Massive Attack`, `Portishead`, `Air`, `Nujabes` 등)
  8. R&B / 네오소울 / 소울 / 펑크 (`SZA`, `Daniel Caesar`, `D'Angelo`, `Erykah Badu`, `Sade`, `Stevie Wonder`, `Marvin Gaye`, `Prince`, `Vulfpeck`, `Tom Misch`, `Khruangbin`, `Silk Sonic`, `Cleo Sol`, `Sault` 등)
  9. 힙합 (`Kendrick Lamar`, `Kanye West`, `Tyler, The Creator`, `Mac Miller`, `A Tribe Called Quest`, `MF DOOM`, `Madvillain`, `J Dilla`, `Outkast`, `Nas`, `Little Simz`, `Joey Bada$$` 등)
  10. 록 / 클래식 록 / 브릿팝 / 메탈 (`Queen`, `The Beatles`, `Pink Floyd`, `Fleetwood Mac`, `David Bowie`, `Nirvana`, `Oasis`, `Blur`, `Deftones`, `Linkin Park`, `Metallica` 등)
  11. 클래식 / 피아노 / 앰비언트 / OST (`Ryuichi Sakamoto`, `Joe Hisaishi`, `Brian Eno`, `Max Richter`, `Ólafur Arnalds`, `Nils Frahm`, `Hania Rani`, `Debussy`, `Chopin`, `Bill Evans`, `Seong-Jin Cho` 등)
  12. 팝 / 글로벌 / 라틴 / 레게 (`Taylor Swift`, `The Weeknd`, `Billie Eilish`, `Charli xcx`, `Caroline Polachek`, `Lana Del Rey`, `Lorde`, `Rosalía`, `Bad Bunny`, `Bob Marley` 등)
  13. 일본 J-pop / 시티팝 / J-rock (`store: "jp"` — `Tatsuro Yamashita`, `Mariya Takeuchi`, `Anri`, `Taeko Ohnuki`, `Fishmans`, `Lamp`, `Kirinji`, `Suchmos`, `Cornelius`, `Yellow Magic Orchestra`, `Hikaru Utada`, `Fujii Kaze`, `King Gnu`, `Vaundy`, `YOASOBI`, `toe` 등)
  14. 한국 인디 / 밴드 / 포크 / 발라드 (`store: "kr"` — `검정치마`, `잔나비`, `혁오`, `실리카겔`, `새소년`, `백예린`, `웨이브투어스`, `카더가든`, `적재`, `루시드폴`, `김동률`, `유재하`, `이소라`, `성시경`, `아이유`, `악뮤` 등)
  15. 한국 R&B / 힙합 / K-pop (`store: "kr"` — `딘`, `크러쉬`, `자이언티`, `콜드`, `오프온오프`, `에픽하이`, `빈지노`, `이센스`, `뉴진스`, `블랙핑크`, `방탄소년단`, `레드벨벳`, `샤이니`, `데이식스` 등)

---

## 3. 단계별 실행 계획 (Tasks 1 ~ 6)

### Task 1: 정책(SSOT) 개정 및 Discogs ADR 정리 (`policy-manager`)
코드 변경 전에 정책 문서를 먼저 개정한다.

- **수정 파일**:
  - `Docs/policies/REC/REC-001-recommendation-engine.md`, `Docs/policies/REC/README.md`
  - `Docs/policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md`
  - `Docs/adr/ADR-0010-in-backend-metadata-recommendation-engine.md`
  - `Docs/adr/ADR-0011-discogs-dump-catalog-import.md` (상태를 `대체됨 (ADR-0010 개정)`으로 바꾸거나 iTunes + 정밀 음악 사전 방식으로 개정)
  - `Docs/policies/CHANGELOG.md`
- **개정 내용**:
  1. **카탈로그 수집원 (REC-001 §3)**: Apple 차트 RSS(`us, gb, jp, kr`) + iTunes Search(시드 아티스트별 지정 스토어 `us`/`kr`/`jp`, 아티스트당 기본 25~30곡). **Discogs 덤프 적재와 수집 시 MusicBrainz 곡별 조회는 사용하지 않는다.**
  2. **곡 장르·사운드 결 구성 (REC-001 §3)**:
     - 우선순위: ① `track-genres.json` 곡 직접 지정(덮어쓰기 및 신규 곡 추가) → ② 시드 아티스트 사전(`seed-artists.json`)의 `genres + vibes` + iTunes 기본 장르(`primaryGenreName`) 합집합.
  3. **디깅 유사도 (REC-001-E)**:
     - $\text{Similarity} = 0.55 \times \text{GenreVibeCosine} + 0.25 \times \text{MoodCosine} + 0.20 \times \text{ArtistRelationScore}$
     - `ArtistRelationScore`: 시드 아티스트와 후보 곡 아티스트가 서로 `related`(직접 연결)이면 `1.0`, 2촌(공통 `related` 공유)이면 `0.4`, 아니면 `0.0`.
     - 시드 아티스트 자신의 다른 곡도 나올 수 있되 `maxPerArtist = 2` 상한을 똑같이 적용(시드 곡 자신만 제외).
  4. **디깅 시드 해석 순서 (REC-001-F)**:
     - ① 카탈로그 일치 곡의 장르·결 → ② `track-genres.json` 직접 지정 → ③ 시드 아티스트가 `seed-artists.json`에 있으면 그 아티스트의 `genres + vibes` → ④ iTunes Search 실시간 1회 조회로 곡 장르 확인 → ⑤ 실패.
  5. **날씨 → 무드 규칙 (REC-001-C, WTR-004)**:
     - 기온 구간을 세분화(`5℃ 미만` 추움, `5~15℃` 선선, `15~25℃` 쾌적, `25℃ 이상` 더움)하고, 기온·시간대 규칙이 날씨 기본 무드를 가감(음수 감쇄 허용 후 0 이상으로 클램프)할 수 있게 한다.
     - 예: `화창(CLEAR)` 기본이 `bright: 1.0, energetic: 0.5, warm: 0.3`이어도 `5℃ 미만` 추운 날씨에서는 `energetic: -0.4, warm: +0.5, calm: +0.5, dreamy: +0.4`가 적용되어 한겨울 화창한 날에 여름 댄스곡 대신 투명한 인디/포크와 따뜻한 재즈/네오소울이 나오게 한다.

---

### Task 2: Discogs 관련 코드 제거 및 도메인 모델 정리 (`:domain`, `:infrastructure`, `:app`)

- **Delete (Discogs 전용 코드 및 테스트 제거)**:
  - `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/discogs/DiscogsDumpReader.kt`
  - `Back/infrastructure/src/test/kotlin/com/musicsearch/back/infrastructure/discogs/DiscogsDumpReaderTests.kt`
  - `Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/ImportCatalogUseCase.kt`
  - `Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/CatalogImportSource.kt`
  - `Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/SeedArtistSelection.kt`
  - `Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/ReleaseRules.kt`
  - `Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/TrackTitleRules.kt`
  - `Back/app/src/main/kotlin/com/musicsearch/back/config/CatalogImportRunner.kt`
  - 관련 테스트 파일(`ImportCatalogUseCaseTests.kt`, `TrackTitleRulesTests.kt`, `CatalogImportRunnerTests.kt` 등)
- **Create / Modify (`:domain`)**:
  - `ArtistProfile` & `ArtistProfileRegistry` 포트 (`Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/ArtistProfileRegistry.kt`):
    - `data class ArtistProfile(val name: String, val store: String = "us", val genres: Set<String>, val vibes: Set<String>, val related: Set<String>)`
    - `interface ArtistProfileRegistry`:
      - `fun findByArtist(artist: String): ArtistProfile?` (정규화 아티스트 키 `TrackKey.ofArtist` 기준 조회, 한글/영문 별칭 `aliases` 지원 가능)
      - `fun relationScore(seedArtist: String, candidateArtist: String): Double` (직접 연결 `1.0`, 공통 연결 보유 `0.4`, 동일 아티스트 `0.5`, 무관 `0.0`)
  - `CatalogSimilarTrackRecommender.kt` 업데이트:
    - 시드 장르 해석: 카탈로그 곡 → `GenreOverrides` → `ArtistProfileRegistry.findByArtist(artist)`의 `genres + vibes` → 외부 `GenreSource`.
    - 점수 계산: `(1 - moodWeight - relationWeight) * genreSim + moodWeight * moodCosine + relationWeight * artistProfiles.relationScore(artist, candidate.artist)`.
  - `RefreshCatalogUseCase.kt` 단순화:
    - `fillMissingGenres`에서 느린 외부 `GenreSource`(MusicBrainz) 호출을 하지 않고, 수집원(`ITunesArtistTrackSource`, `AppleChartTrackSource`)이 가져온 `sourceGenres` + `ArtistProfileRegistry`의 `genres + vibes`를 즉시 곡의 `genres`로 병합해 저장한다!
    - 인기도 계산: 차트 순위가 있는 곡은 `PopularityCalculator` 점수, 차트 밖 iTunes 곡은 해당 아티스트의 iTunes 반환 순서(인기순 1~N위)를 바탕으로 `0.1 ~ 0.6` 구간의 완만한 기본 인기도를 부여한다.

---

### Task 3: `ITunesArtistTrackSource` 스토어별 수집 & 날씨 무드 감쇄 지원 (`:infrastructure`)

- **Modify**: `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/apple/ITunesArtistTrackSource.kt`
  - 입력으로 `List<String>` 대신 `List<ArtistProfile>`(또는 `(name, store, defaultGenres)`)을 받는다.
  - 아티스트마다 지정된 `store`(`us`, `kr`, `jp`)를 `country` 쿼리 파라미터로 넘겨 검색한다.
  - 검색 결과 곡의 `sourceGenres`에 `iTunes primaryGenreName` + 해당 `ArtistProfile`의 `genres + vibes`를 함께 담아 반환한다.
  - 아티스트 이름에 별칭(`aliases`, 예: `"검정치마"` / `"The Black Skirts"`)이 있으면 `TrackKey.ofArtist` 비교 시 둘 다 같은 아티스트로 인정한다.
- **Modify**: `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/table/RuleWeatherMoodMapper.kt`
  - 기온·시간대 규칙이 음수 가중치(예: `5℃ 미만`일 때 `energetic: -0.4`)를 가질 수 있게 허용하고, 합산 후 각 무드 차원 값을 `coerceAtLeast(0.0)`으로 클램프하여 `SparseVector`를 생성한다.
- **검증**:
  ```bash
  cd Back
  export JAVA_HOME=~/.jdks/corretto-21.0.12.1
  ./gradlew :domain:test :infrastructure:test
  ```

---

### Task 4: AI 정밀 음악 사전 4종 구축 (`Back/app/src/main/resources/recommendation/`)

1. **`genre-taxonomy.json` & `genre-mood.json`**:
   - 21개 대분류 + ~300개 세부 장르 + **60개 이상의 `vibe:*` 태그** 정의 및 무드 벡터 매핑.
2. **`weather-mood.json`**:
   - 8종 날씨 × 기온 구간(`below 5`, `5..15`, `15..25`, `atLeast 25`) × 시간대별 정밀 무드 가감 규칙 작성 (특히 `화창 + 추운 날`, `비 오는 밤/새벽`, `눈 오는 날`, `무더운 여름 낮`의 개연성 강화).
3. **`seed-artists.json`**:
   - §2.2의 15개 음악 씬별로 빠짐없이 **약 850~1,000명의 `ArtistProfile` (`name`, `aliases`, `store`, `genres`, `vibes`, `related`)** 작성.
   - `Mk.gee`, `Dijon`, `mlbuch`, `Jai Paul`, `Nourished by Time`, `Choker`, `Saya Gray`, `Vegyn`, `The Blue Nile`, `Prefab Sprout`, `Talk Talk`, `Arthur Russell` 등 핵심 디깅 계보 아티스트 필수 포함.
   - 한국(`store: "kr"`), 일본(`store: "jp"`) 아티스트는 한글/원문 이름과 영문 별칭(`aliases`)을 함께 적어 iTunes 매칭률 100% 달성.
4. **배선 테스트 검증**:
   ```bash
   cd Back
   export JAVA_HOME=~/.jdks/corretto-21.0.12.1
   ./gradlew :app:test --tests '*RecommendationWiringTests'
   ```

---

### Task 5: 카탈로그 수집 실행 및 추천 품질 검증

1. 기존 `~/.musicsearch/catalog.db`를 백업/초기화하고 새 iTunes + Apple 차트 수집 실행 (아티스트당 25~30곡, 약 35~40분 소요, MusicBrainz 호출 없음):
   ```bash
   cd Back
   export JAVA_HOME=~/.jdks/corretto-21.0.12.1
   ./gradlew :app:bootRun --args='--recommendation.refresh.run-once=true --spring.main.web-application-type=none'
   ```
2. 적재 결과 확인:
   - 총 곡 수, 아티스트 수, 빈 장르 곡 수(`0`이어야 함) 확인.
   - 디깅 테스트: `Mk.gee — Are You Looking Up`, `Clairo — Bags`, `Radiohead — Creep`, `아이유 — 밤편지` 호출 시 연결망과 사운드 결을 따라 개연성 있는 20곡(Spotify 이미지 100% 포함)이 나오는지 확인.
   - 날씨 테스트: `CLEAR + 2℃`, `RAIN + 15℃ 밤`, `CLEAR + 30℃ 낮`에서 계절·온도에 맞는 곡들이 나오는지 확인.

---

### Task 6: iOS 디깅 화면 백엔드 연동 (#7, 맥에서 진행)

백엔드 카탈로그와 추천 품질 확인이 끝나면 `Docs/superpowers/plans/2026-10-26-sim-findings-refactor-plan.md`의 **Part B (디깅 iOS 전환, #7)** 를 이어서 진행한다:
- `MusicDigging` 모듈이 Last.fm 대신 백엔드 `GET /api/v1/curation/similar?title=&artist=`를 호출하도록 전환하고 Last.fm 유사곡 호출 코드를 제거한다.
