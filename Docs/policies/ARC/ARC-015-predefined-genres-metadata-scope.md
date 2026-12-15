# [ARC-015] 다계층 세부장르 체계 및 곡·앨범 메타데이터 범위

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정 (개정)` | 장르 도메인 및 메타데이터 (`GenreTaxonomy`, `ArchiveEditor`) | `Shared/Core`, `Features/Archive`, `Back` | 2026-12-15 |

---

## 1. 정책 개요
아카이브(곡·앨범)의 분류 기준으로 **백엔드 다계층 장르 사전(`genre-taxonomy.json`)의 세부장르 ID 체계**를 단일 기준으로 사용하며, 서버 자동 제안 후 사용자가 직접 교정·확정하는 규칙과 앨범 유형 한글 매핑을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 구분 | 목록 및 매핑 규칙 |
| :--- | :--- |
| **기준 장르 체계** | 백엔드 `genre-taxonomy.json`의 다계층 세부장르 ID (대분류 → 중분류 → 세부장르). 기존 13종 평면 프리셋(`Pop`, `Rock`, `Jazz`, ...)은 폐기하고, 기존 저장 데이터는 동명 대분류·세부장르 ID로 자동 매핑해 하위 호환 유지 |
| **자동 제안 및 사용자 확정** | 곡·앨범 아카이브 시 서버(`POST /api/v1/genres/suggest`)가 카탈로그·아티스트 사전·iTunes 장르 순으로 세부장르를 제안하며, 사용자는 제안 항목을 제거하거나 사전 자동완성으로 직접 추가·교정해 확정 |
| **화면 표기** | 화면 문구는 대분류와 세부장르를 나누지 않고 **장르**로 표기한다(기록 시트 '장르'·'장르 추가', 필터 시트 '장르', 지도 시트 '연결된 내 장르'). 정책·코드 용어 '세부장르'는 유지 |
| **장르 검색 (기록 시트 '장르 추가')** | 대소문자와 공백·`-`·`_`·`'`를 무시하고 장르 이름에 검색어가 들어간 장르를 후보로 보인다(이미 고른 장르 제외). 순서: ① 이름이 검색어와 같음 → ② 이름이 검색어로 시작 → ③ 이름 속 낱말이 검색어로 시작 → ④ 그 밖에 포함. 같은 단계에서는 짧은 이름, 그다음 알파벳순 (예: `hip hop` → hip-hop, hip hop soul, korean hip-hop, abstract hip hop …) |
| **커스텀 태그 분리** | 정형 장르 사전 밖의 개인 분류·인상은 장르 필드가 아닌 커스텀 태그([ARC-017](./ARC-017-custom-tagging-system.md))로 분리 기록 |
| **앨범 유형 (`albumType`) 매핑** | `album` → **정규**, `single` → **싱글**, `compilation`/`ep` → **EP**, 기타 → **기타** |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 아카이브 기록 화면 진입 시 서버 제안 세부장르가 칩으로 미리 채워집니다.
- 사용자가 세부장르를 확정·저장하면 2D 취향 지도([MAP-001](../MAP/MAP-001-2d-spatial-genre-map.md))의 해당 세부장르 밀도에 즉시 반영됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 서버 제안 조회 실패 또는 오프라인 시에도 로컬에 캐시된 장르 사전 자동완성으로 사용자가 직접 세부장르를 지정해 저장할 수 있습니다.
- **연관 정책 / 안건**:
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)
- [ARC-009: 다중 장르 필터링](./ARC-009-multi-genre-filter-and-condition.md)
- [ARC-019: 앨범-트랙 연결 아카이빙 및 기준점(Anchor)](./ARC-019-album-track-archive-and-anchor.md)
- [MAP-001: 2D 공간 타이포그래피 장르 맵](../MAP/MAP-001-2d-spatial-genre-map.md)
- [ADR-0014: 아카이브 중심·순수 장르 그래프 및 2D 공간 맵](../../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `Back/app/src/main/resources/recommendation/genre-taxonomy.json`
- Shared: `Shared/Core/Domain/Archive/Sources/UseCases/SuggestGenresUseCase.swift`, `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (곡·앨범을 고르면 제안 장르를 칩에 더함, 장르 맵 이름으로 추가 후보 검색) (#41), 검색 순서 `Shared/Features/ArchiveEditor/Sources/GenreSearchRanking.swift`

### 주요 값 및 원문 표현식
- `세부장르 ID 단일 기준, 서버 제안(POST /api/v1/genres/suggest) → 사용자 교정·확정, 기존 13종 평면 장르는 하위 호환 매핑`

### 검증 방법
- `Phase 1·2 전환 시 백엔드 장르 제안 테스트 및 아카이브 마이그레이션 테스트 추가`

- `Shared ArchiveEditorInteractorTests`: 곡·앨범 선택 시 제안 칩, 제안 실패 시 칩 비움, 후보 검색·추가·제거

### 비고
- `전환 전 기존 iOS 코드는 PredefinedGenre 13종으로 동작`

- `Shared는 제안이 실패해도 알럿을 띄우지 않고 칩을 비워 둔다. 정책에 정한 동작이 없다`

### 변경 이력
- `2026-12-15 장르 검색 규칙 추가: 공백·하이픈 무시, 같음→시작→낱말 시작→포함 순으로 정렬 (hip hop으로 hip-hop을 못 찾던 문제)`
- `2026-12-14 지역 이름 대분류 kpop·jpop 제거(pop 등으로 합침), 기존 기록은 세부장르 id로 남아 영향 없음 (#78)`
- `2026-12-03 개정: 13종 평면 장르 폐기 → 백엔드 다계층 세부장르 체계 통일 및 서버 자동 제안·사용자 확정 규칙 도입 (ADR-0014)`
- `2026-12-08 화면 표기를 세부장르에서 장르로 통일 (데이터·제안 규칙 변경 없음, #44)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-06 구현 근거 코드·검증 방법 추가: Shared 장르 제안 유스케이스와 기록 화면 장르 칩 (#41)`
</details>
