# [ADR-0012] 카탈로그를 iTunes 스토어별 수집과 직접 만든 음악 사전으로

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `부분 대체됨 (→ ADR-0021, 장르 사전 출처)` | 2026-10-27 | `Back` (`:domain` 수집·추천, `:infrastructure` iTunes·표 어댑터, `:app`) | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [WTR-004](../policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md) |

---

## 1. 배경
[ADR-0011](./ADR-0011-discogs-dump-catalog-import.md)로 Discogs 덤프에서 시드 아티스트 곡 6.9만 곡을 옮겨 왔다. 재적재와 측정(2026-10-26)에서 한계가 드러났다.

1. **잡음이 끝없이 들어온다.** 부틀렉·팬미팅 부록·보너스 트랙·오타가 섞여 규칙을 계속 더해야 했다. 미발매곡을 거르려던 규칙(정식 유통 흔적 없는 곡)은 Discogs가 작은 자체 발매에도 대표 음반 묶음을 만들어 0곡을 걸렀다.
2. **장르가 거칠다.** Discogs 장르는 발매(앨범) 단위의 `Pop`, `Rock`, `Indie` 수준이라 디깅에서 결이 맞는 가수로 이어지지 못했다.
3. **Spotify 일치율이 낮다.** 무작위 60곡 중 83%만 일치했고, 가수 표기(`Notorious B.I.G.`, `Antonio Carlos Jobim`) 차이로 응답이 20곡을 못 채웠다.
4. **인기 곡이 빠진다.** 아티스트당 상한을 "실린 발매 수"로 고르니 재발매가 많은 예전 곡이 자리를 차지해 IU "밤편지"가 빠졌다.

사용자는 곡은 정식 스트리밍 음원에서만 받고, 장르·결·가수 관계는 직접 정하기로 했다.

## 2. 결정
1. **곡은 iTunes Search에서 받는다.** 가수 사전의 가수마다 지정 스토어(`us`/`kr`/`jp`)에서 가수명으로 검색(`attribute=artistTerm`)해 가수당 30곡, 가수 이름(별칭 포함)이 일치하는 곡만 쓴다. 인기도용 Apple 차트 RSS는 유지한다.
2. **장르·사운드 결·연결망은 직접 만든 가수 사전(`seed-artists.json`)에서 온다.** 가수마다 `name, aliases, store, genres, vibes, related`를 적고, 가수의 `genres + vibes`를 그 가수 곡의 기본 장르로 쓴다. 곡마다 다르면 `track-genres.json`으로 덮어쓴다. 사전은 기동 시 검증하고 어기면 기동 실패다.
3. **디깅 점수에 가수 연결망을 더한다.** 0.55 장르·결 + 0.25 무드 + 0.20 연결망(직접 1.0, 공통 연결 0.4, 같은 가수 0.5).
4. **MusicBrainz와 Discogs를 제거한다.** 수집 때 곡 장르·상위 장르 조회와 디깅 시드 실시간 조회 모두 쓰지 않는다. 시드 실시간 조회는 iTunes로 바꾼다.
5. **사전은 15개 음악 씬 단위로 만든다.** 핵심 5개 씬(약 300명)으로 먼저 적재·측정하고 넓힌다.

[ADR-0010](./ADR-0010-in-backend-metadata-recommendation-engine.md)의 엔진 구조(포트-어댑터, 메모리 스냅샷, 점수·선택)는 그대로이며, 카탈로그 수집과 장르 출처만 이 결정으로 바뀐다. ADR-0011은 이 결정으로 대체한다.

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **Discogs 규칙 보강 (ADR-0011 유지)** | 이미 구현·적재됨, 곡 수 많음 | 잡음 유형마다 규칙이 늘어남. 미발매곡은 Discogs 정보로 구분 불가. 장르가 거침 |
| **MusicBrainz 곡 장르 (ADR-0010 원안)** | 곡 단위 장르 | 초당 1회 제한으로 적재 10시간~2일, 장르 빈 곡 많음 |
| **Spotify 메타데이터·공개 데이터셋** | 곡 단위 장르·인기도 | 약관상 저장 금지 |
| **Last.fm 태그** | 사용자 태그가 풍부 | 결과가 불안정해 ADR-0010에서 이미 제거 |
| **곡 단위로만 장르 지정** | 곡마다 정확 | 수만 곡을 사람이 지정할 수 없음. 가수 기본값 + 곡 예외로 절충 |

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 정식 음원만 들어와 잡음 규칙이 거의 필요 없음. Spotify 곡명과 가까움. 외부 장르 조회가 없어 적재가 가수 수 × 3초(1,000명 약 50분). 장르·결·연결망을 우리가 통제해 디깅 개연성을 설계할 수 있음 |
| **감수하는 것** | 가수 사전을 사람이 만들고 관리해야 한다. AI 초안에는 틀린 정보가 섞일 수 있어 기동 시 검증과 사람 검토가 필요하다 |
| **감수하는 것** | 같은 가수의 곡은 기본적으로 같은 장르다. 스타일이 다른 곡은 `track-genres.json`으로 덮어써야 한다 |
| **감수하는 것** | 사전에 없는 가수는 카탈로그에 없고, 디깅 시드로 오면 연결망 점수가 0이다 |
| **감수하는 것** | iTunes 검색 결과는 가수당 30곡이라 대표곡 위주다. 깊은 수록곡은 빠질 수 있다 |

## 5. 구조

```mermaid
flowchart LR
    subgraph infrastructure
        IT[iTunes Search<br/>스토어별 artistTerm]
        CH[Apple 차트 RSS]
        DICT[seed-artists.json<br/>가수 사전]
    end
    subgraph domain
        REG[ArtistProfileRegistry]
        RF[RefreshCatalogUseCase]
        SIM[디깅 추천<br/>장르·결 + 무드 + 연결망]
    end
    DICT --> REG
    IT & CH --> RF
    REG --> RF
    REG --> SIM
    RF --> DB[(catalog.db)]
    DB --> SIM
```

## 6. 관련 문서
- 설계: `Docs/superpowers/plans/2026-10-26-itunes-curated-catalog-and-vibe-graph-plan.md`
- 실행 계획: `Docs/superpowers/plans/2026-10-27-itunes-catalog-execution-plan.md`
- 이슈: carti1108/MusicSearch#14
