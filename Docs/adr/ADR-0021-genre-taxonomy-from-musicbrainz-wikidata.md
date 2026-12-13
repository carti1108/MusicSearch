# [ADR-0021] 장르 사전을 MusicBrainz 장르 목록 + Wikidata 관계 + AI 보완으로

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `부분 대체됨 (→ ADR-0022, 장르 관계 출처)` | 2026-12-12 | `Back` (장르 사전 `genre-taxonomy.json`, 가져오기 도구) | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [ARC-015](../policies/ARC/ARC-015-predefined-genres-metadata-scope.md), [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md) |

---

## 1. 배경
[ADR-0012](./ADR-0012-itunes-catalog-and-curated-music-dictionary.md)로 장르를 직접 만든 사전에서 정했다. 2026-12-12 기준 한계는 다음과 같다.

1. 장르 사전은 445개이고 장르 사이 연결(`relations`)은 54건이라 360개는 어디에도 연결되지 않는다.
2. 지도에는 가수 사전의 가수가 쓰는 90개만 오른다. blues·classical·dance·metal·ost·reggae 대분류는 가수가 없어 지도에서 통째로 빈다.
3. 장르마다 가수를 채워 해결하려면 가수 1,450~4,000명을 새로 넣어야 한다.

#78에서 지도는 내가 기록한 장르와 그 인접 장르만 그리기로 했다([MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md)). 지금 필요한 것은 가수가 아니라 빠짐없는 장르 목록과 장르 사이 연결이다.

## 2. 결정
1. **장르 목록은 MusicBrainz 공식 API(`/ws/2/genre/all`)에서 받는다.** 2,230개(CC0). 기존 445개는 지우지 않고, MusicBrainz와 철자가 다르면 별칭으로 잇는다.
2. **장르 사이 관계는 Wikidata SPARQL 쿼리로 받는다.** MusicBrainz 장르 ID(P8052)로 같은 장르를 잇고 상위 장르(P279)·영향(P737)을 가져온다(CC0). 2026-12-12 확인: P8052가 붙은 장르 2,178개, 그중 상위 장르가 MusicBrainz 장르인 것 1,508개.
3. **비는 곳은 AI 초안으로 채운다.** 관계가 없는 장르와 대분류가 정해지지 않은 장르만 대상이며, 출처를 `ai`로 표시하고 사람이 검토한다.
4. **가져오기는 백엔드 Gradle 작업으로 손으로 실행한다.** 결과는 `genre-taxonomy.json`에 저장하고 앱·서버는 실행 중에 외부를 호출하지 않는다. 기동 시 이름 중복, 없는 장르 참조, 상위 장르 순환, 대분류 누락을 검사해 어기면 기동 실패다.
5. **ADR-0012 중 장르 출처만 이 결정으로 바뀐다.** iTunes 곡 수집과 가수 사전은 그대로다.

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **445개 유지 + AI로 연결만 채움** | 일이 가장 작음 | 빠지는 장르가 남음 |
| **장르 목록·관계를 전부 AI로** | 형식이 일관됨 | 목록 자체를 검증할 기준이 없고 틀린 장르가 섞임 |
| **MusicBrainz 장르별 조회로 관계 받기** | 출처가 하나 | API가 장르 관계를 주지 않음(2026-12-12 확인), 2,230번 호출 |
| **MusicBrainz 전체 DB 덤프** | 관계까지 있음 | 수 GB라 장르만 쓰기엔 과함 |
| **가수를 늘려 장르 채움** | 유사도 품질이 좋아짐 | 가수 1,450~4,000명 추가 필요, 지도에는 필요 없음 |

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 공개 장르가 거의 다 들어온다. 연결이 출처 있는 데이터가 된다. 갱신할 때 같은 도구를 다시 돌린다 |
| **감수하는 것** | Wikidata 관계에 틀린 연결이 섞일 수 있고 AI 항목은 사람이 검토해야 한다 |
| **감수하는 것** | 가수가 없는 장르는 그래프 점수만으로 위치가 정해져 가수가 있는 장르보다 덜 정확하다 |
| **감수하는 것** | 장르 이름은 영문 소문자 그대로다 |

## 5. 구조

```mermaid
flowchart LR
    MB[MusicBrainz API<br/>장르 목록] --> IMP[importGenreTaxonomy<br/>Gradle 작업]
    WD[Wikidata SPARQL<br/>P279·P737] --> IMP
    OV[genre-overrides.json<br/>AI 초안·사람 검토] --> IMP
    LEG[기존 445개] --> IMP
    IMP --> TAX[genre-taxonomy.json]
    TAX --> SRV[서버 기동 검증<br/>장르 그래프·지도]
```

## 6. 관련 문서
- 이슈: carti1108/MusicSearch#78
- 대체 범위: [ADR-0012](./ADR-0012-itunes-catalog-and-curated-music-dictionary.md)의 장르 출처
