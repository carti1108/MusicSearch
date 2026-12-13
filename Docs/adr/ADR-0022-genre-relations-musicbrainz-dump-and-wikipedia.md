# [ADR-0022] 장르 관계 출처에 MusicBrainz 덤프와 Wikipedia 정보 상자 추가

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-12-12 | `Back` (장르 사전 가져오기 도구) | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md) |

---

## 1. 배경
[ADR-0021](./ADR-0021-genre-taxonomy-from-musicbrainz-wikidata.md)에서 장르 관계를 Wikidata(P279·P737)로 받기로 했다. 첫 실행(2026-12-12)에서 다음이 드러났다.

1. Wikidata 관계는 빠지거나 틀린 곳이 많다. shoegaze에 alternative rock이 없고, bossa nova의 상위가 latin, jersey club의 상위가 edm이다.
2. MusicBrainz는 편집자가 직접 관리하는 장르 관계(하위 장르, 융합, 영향)가 있지만 API(`/ws/2/genre/{id}?inc=genre-rels`)로는 나오지 않는다(2026-12-12 확인). 장르 JSON 덤프도 없고 전체 DB 덤프에만 있다.
3. 장르의 실제 뿌리(예: deconstructed club ← jersey club, footwork, grime)는 MusicBrainz에도 일부만 있고, 영어 Wikipedia 장르 문서의 정보 상자에 가장 촘촘하게 적혀 있다. 표본 30개 중 29개에 정보 상자가 있었다.

## 2. 결정
1. **MusicBrainz 장르 관계는 전체 덤프(`mbdump.tar.bz2`, CC0)에서 받는다.** 받으면서 `genre`, `l_genre_genre`, `link`, `link_type` 표만 읽고 바로 끊는다(약 3분). `subgenre`는 앞이 상위 장르, `fusion of`는 뒤가 구성(상위) 장르, `influenced by`는 관련 장르다.
2. **Wikipedia 정보 상자(`Infobox music genre`)를 공식 API로 읽는다(CC BY-SA, 출처 표기).** 각주를 지운 뒤 링크만 장르로 본다. `stylistic_origins`는 이 장르의 뿌리, `subgenres`에 적힌 장르는 이 장르에 속하고, `derivatives`에 적힌 장르는 이 장르를 뿌리로 갖는다. `fusiongenres`는 링크가 부정확해(drill 문서의 "Jersey club"이 실제로는 jersey drill) 관련 장르로만 잇는다. 문서 제목과 MusicBrainz 장르는 Wikidata 사이트링크로 잇고, 사이트링크가 리다이렉트인 장르는 넘어간 문서의 주인으로 보지 않는다.
3. **상위 장르 순서**: MusicBrainz → Wikipedia → 기존 사전 → Wikidata(아직 상위 장르가 없을 때만) → 보정 파일. 순환이 생기는 연결은 버린다. 다른 상위 장르를 거쳐 닿는 먼 조상은 Wikidata에서 온 연결일 때만 지운다. MusicBrainz·Wikipedia 뿌리까지 지우면 techno에서 house가 빠지는 식으로 진짜 뿌리가 사라진다.
4. **하위 장르로 속한 장르와 뿌리 장르를 모두 상위 장르로 본다**(REC-001-A `parentIds`는 계보·뿌리).
5. **대분류는 속한 장르로 정한다.** 속한 장르는 MusicBrainz `subgenre`, Wikipedia `subgenres`다. 속한 장르가 없을 때만 뿌리 장르로 정한다. 뿌리가 여러 대분류에 걸친 장르(deconstructed club ← jersey club·grime·techno)의 대분류가 뿌리 개수에 흔들리지 않게 하기 위함이다.

ADR-0021의 장르 목록(MusicBrainz API)·기존 사전 보존·AI 보완·실행 중 외부 호출 없음은 그대로다.

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **Wikidata만 쓰기 (ADR-0021 유지)** | 쿼리 한 번 | 빠지거나 틀린 관계가 많음 |
| **MusicBrainz 장르 웹 페이지 2,230개 읽기** | 덤프보다 적게 받음 | 공식 데이터 창구가 아님 |
| **AI가 모든 장르의 상위 장르를 정함** | 빈 곳이 없음 | 출처 없는 판단이 많아 검토량이 큼 |
| **뿌리 장르는 관련 장르로만** | 대분류가 흔들리지 않음 | 계보가 지도·그래프 점수에 반영되지 않음. 대분류는 결정 5로 따로 막음 |

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 장르의 실제 뿌리가 이어진다. 출처 있는 관계가 늘어 AI 보완 대상이 준다 |
| **감수하는 것** | 덤프는 실행마다 2~3GB를 받기 시작한다(필요한 표 뒤에서 끊음) |
| **감수하는 것** | Wikipedia 뿌리 목록이 긴 장르(post-rock 17개 등)는 연결이 많아 유사도가 흐려질 수 있다 |
| **감수하는 것** | 영어 문서가 없는 장르(약 730개)는 MusicBrainz·Wikidata·AI에 기댄다. Wikipedia 사용은 출처 표기가 필요하다 |

## 5. 관련 문서
- 대체 범위: [ADR-0021](./ADR-0021-genre-taxonomy-from-musicbrainz-wikidata.md)의 장르 관계 출처
- 이슈: carti1108/MusicSearch#78
