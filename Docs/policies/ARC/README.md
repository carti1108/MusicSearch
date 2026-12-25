# 📦 ARC (Archive - 보관함) 정책 가이드

MusicSearch 보관함의 트랙 추가·수정·삭제, 전역 원터치 보관 제스처, 무제한 커스텀 해시태그 및 스마트 폴더 연계, SwiftData 로컬 영구 저장 및 Local-First 클라이언트-서버 동기화, 폴더 내보내기(Spotify 플레이리스트, 목록 공유) 정책입니다.

---

## 1. 보관함 핵심 사용자 흐름

```mermaid
flowchart TD
    subgraph 등록및수정["1. 트랙 등록 및 수정"]
        A[트랙 수기 등록 / 외부 검색] --> B{필수값 유효성 검증<br/>ARC-001}
        B -- 실패 --> C[시스템 알럿 안내<br/>ARC-014]
        B -- 성공 --> D[기본 메타데이터 부여<br/>ARC-002, ARC-015]
        D --> E[SwiftData 로컬 저장<br/>ARC-003, ARC-004]
    end

    subgraph 탐색및관리["2. 탐색 및 목록 관리"]
        E --> F[메인 목록 최신순 정렬<br/>ARC-008]
        F --> G[다중 장르 필터링<br/>ARC-009, ARC-010]
        F --> H[좌측 스와이프 즉시 삭제<br/>ARC-005]
    end

    subgraph 스마트폴더및내보내기["3. 스마트 폴더 및 내보내기"]
        E --> I[4종 가상 스마트 폴더 자동 분류<br/>ARC-006]
        I --> J{연도별 폴더?<br/>ARC-007}
        J -- Yes --> K[연도 -> 월 -> 주차 3단계 드릴다운]
        J -- No --> L[장르/별점 즉시 트랙 노출]
        K & L --> M{내보내기 방식<br/>ARC-011}
        M -- Spotify --> N[플레이리스트 생성<br/>ARC-012, ARC-013]
        M -- 목록 공유 --> O[곡 목록 글을 공유 시트로]
    end
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **ARC-001** | 신규 트랙 입력 검증 | 곡명/가수 필수, 장르 ≥ 1개, 메모 ≤ 500자, 샘플 원곡 각 ≤ 100자, 이미지 ≤ 5MB | 위반 시 저장 버튼 비활성화 또는 경고 알럿 | [상세보기](./ARC-001-new-track-input-validation.md) |
| **ARC-002** | 기본 메타데이터 설정 | 기본 평점 3.0점, 기본 앨범유형 '정규', 청취일 현재일시 | 입력 폼 진입 시 자동 세팅 | [상세보기](./ARC-002-default-metadata-values.md) |
| **ARC-003** | 중복 저장 및 용량 | 같은 기록(종류+제목+아티스트, 곡은 앨범 이름까지, 대소문자·공백 무시)은 하나만, 용량 무제한 | 검색 고르기·하트·저장 시 기존 기록 열기, 검색 결과 하트 바로 저장 | [상세보기](./ARC-003-duplicate-save-and-unlimited-quota.md) |
| **ARC-004** | 트랙 수정 모드 처리 | 기존 고유 ID 및 플랫폼 ID 불변 유지, 메타데이터만 갱신 | 외부 음원 검색 버튼 숨김 | [상세보기](./ARC-004-track-edit-mode-handling.md) |
| **ARC-005** | 스와이프 즉시 삭제 | 확인 알럿 없이 즉시 목록 제거 (낙관적 UI 반영), 풀 스와이프 차단 | 좌측 스와이프 후 [삭제] 탭 | [상세보기](./ARC-005-swipe-immediate-deletion.md) |
| **ARC-006** | 4대 스마트 폴더 체계 | 수동 폴더 없음. 발매연도/청취연도/장르/별점 실시간 자동 집계 | 서브타이틀 '{count} 곡' 노출 | [상세보기](./ARC-006-smart-folders-classification.md) |
| **ARC-007** | 연도별 계층 드릴다운 | 발매/청취연도는 연도 → 월('{MM}월') → 주차('{week}주차') 3단계 드릴다운 | 장르/별점은 1단계 즉시 노출 | [상세보기](./ARC-007-year-folder-hierarchical-drilldown.md) |
| **ARC-008** | 보관함 메인 목록 정렬 | 청취일 최신순 고정. 대시보드 카드는 폐지하고 통계 탭으로 옮김(ARC-024) | - | [상세보기](./ARC-008-main-list-sorting-and-dashboard.md) |
| **ARC-009** | 다중 조건 필터링 | 필터 시트에 종류·세부장르, 복수 장르 선택 시 교집합(AND) 적용 | 필터 해제 시 전체 트랙 노출 | [상세보기](./ARC-009-multi-genre-filter-and-condition.md) |
| **ARC-010** | 검색 디바운스 규격 | 로컬 보관함 검색 300ms, 외부 Spotify 음원 검색 500ms (20건 제한) | 결과 0건 시 '검색 결과가 없습니다.' | [상세보기](./ARC-010-search-debounce-and-query-limits.md) |
| **ARC-011** | 폴더 내보내기 방식 | [내보내기]에서 `Spotify`(플레이리스트 생성, 토큰 필수)·`목록 공유`(계정 불필요, `제목 - 아티스트 링크` 한 줄씩) 고르기 | Spotify 미연동 시 'Spotify 연동 필요' 알럿, 목록 공유는 시스템 공유 시트 | [상세보기](./ARC-011-spotify-exclusive-playlist-export.md) |
| **ARC-012** | 플레이리스트 명명/청크 | 플레이리스트명: `MusicSearch Archive - {폴더명}`, 최대 100곡 단위 청크 | 실패 트랙 누적 후 계속 진행 | [상세보기](./ARC-012-playlist-naming-and-batch-chunks.md) |
| **ARC-013** | 내보내기 진행률/결과 | 반투명 오버레이 + ProgressView, 화면 이탈 시 즉시 취소 | 완료 시 '성공: N곡, 실패: M곡' 알럿, 작업 전체 실패 시 '내보내기 실패' 알럿 | [상세보기](./ARC-013-export-progress-cancellation-results.md) |
| **ARC-014** | 시스템 알럿 문구 표준 | 입력오류, 메모초과, 이미지초과, Spotify연동 등 전수 문구 표준화 | 표준 정의 문구 엄격 준수 | [상세보기](./ARC-014-archive-system-alerts-and-texts.md) |
| **ARC-015** | 13종 기본 추천 장르 | 13종 프리셋 장르 제공, 커스텀 장르 확장 합산, 앨범타입 국문 매핑 | Pop, Rock, Jazz 등 13종 기본 칩 | [상세보기](./ARC-015-predefined-genres-metadata-scope.md) |
| **ARC-016** | 전역 원터치 보관 제스처 | 카드 더블탭(0.35s), 리스트 좌측 스와이프 즉시 보관, 3대 제스처 공존 | 🔖 팝업 및 순차 넛지 노출 | [상세보기](./ARC-016-no-collision-one-touch-bookmark.md) |
| **ARC-017** | 자유 커스텀 태그 시스템 | 편집 화면 자유 `#` 태그(20자, 정규화), 필터 시트 AND, 폴더 태그 탭 | 태그별 필터·폴더·내보내기 | [상세보기](./ARC-017-custom-tagging-system.md) |
| **ARC-018** | 클라이언트-서버 동기화 | Local-First 즉시성, LWW 충돌 해결, Soft Delete(30일 톰스톤), 일괄 업로드 | 상태바 동기화 인디케이터 | [상세보기](./ARC-018-archive-client-server-sync.md) |
| **ARC-020** | 기록 시트 닫기 확인 | 처음 연 상태에서 바뀐 내용이 있으면 ✕·쓸어내리기 때 확인 창, 없으면 바로 닫기 | '작성 중인 내용이 저장되지 않았어요.' 저장·변경 내용 버리기·계속 편집 | [상세보기](./ARC-020-editor-dismiss-confirmation.md) |
| **ARC-021** | 아카이브 홈 보기 방식 | 캐러셀(기본)·리스트·앨범 벽, 고른 보기는 기기에 저장 | 보기 메뉴 '캐러셀'·'리스트'·'앨범 벽' | [상세보기](./ARC-021-archive-home-display-mode.md) |
| **ARC-022** | 내 체크리스트 | 설정 탭에서 체크 항목 추가·이름·순서·삭제(개수 제한 없음, 이름 1~20자), 기본 인트로·1분까지·끝까지, 필터 AND | 삭제 확인 '{이름}' 체크를 지우면 모든 기록에서 이 체크가 사라져요 | [상세보기](./ARC-022-my-checklist.md) |
| **ARC-023** | 기록에서 음악 앱으로 듣기 | 기록 시트 위쪽·길게 누르기 메뉴에서 고른 앱(SET-002)으로 곡·앨범 열기, ID 없으면 `제목 아티스트` 검색 | `{앱 이름}에서 듣기` | [상세보기](./ARC-023-listen-in-music-app.md) |
| **ARC-024** | 많이 들은 아티스트 통계 | 통계 탭, 참여 아티스트별 기록 수(곡·앨범, feat.·`, ` 나눔, 대소문자·공백 무시), 기록 수→최근→이름 순, 요약 줄(총 기록·아티스트 수·최빈 장르) | 아티스트 누르면 기록 목록 시트, 0건 '아직 쌓인 통계가 없어요' | [상세보기](./ARC-024-top-artist-stats.md) |

---

## 3. 검토 중인 안건 (Open Questions)
보관함 도메인과 관련하여 기획 또는 개발 협의가 진행 중인 항목입니다:
* ✅ **[OQ-ARC-001] 동일 곡 중복 저장 무제한 허용 재검토** ([ARC-003](./ARC-003-duplicate-save-and-unlimited-quota.md)에서 해결): 같은 기록은 하나만 두고 다시 저장하면 기존 기록을 엶 (2026-12-12, #71).
* ⚠️ **[OQ-ARC-002] 트랙 삭제 시 확인 팝업 부재** ([ARC-005](./ARC-005-swipe-immediate-deletion.md) 관련): 실수 삭제 방지를 위한 확인 얼럿 또는 Undo 토스트 도입 검토.
* ✅ **[OQ-ARC-003] 커스텀 폴더 기능 미구현/잔재 코드 정리** ([ARC-017](./ARC-017-custom-tagging-system.md)에서 해결): `FolderType.custom`을 태그별 폴더(`FolderType.tag`)로 바꿔 폴더 태그 탭에 씀 (2026-12-11, #69).
* ⚠️ **[OQ-ARC-004] 다중 장르 필터의 교집합(AND) 조건** ([ARC-009](./ARC-009-multi-genre-filter-and-condition.md) 관련): 복수 선택 시 결과 0건 방지를 위한 합집합(OR) 전환 검토.
* ✅ **[OQ-ARC-005] 플레이리스트 Export 오류 무시 버그** ([ARC-013](./ARC-013-export-progress-cancellation-results.md)에서 해결): 작업 전체가 실패하면 완료 알럿 대신 '내보내기 실패' 알럿을 띄움 (2026-12-25, #111).
* ⚠️ **[OQ-ARC-006] Apple Music 연동 지원 여부** ([ARC-011](./ARC-011-spotify-exclusive-playlist-export.md) 관련): 향후 MusicKit 추가 지원 여부 확인 필요.
* ⚠️ **[OQ-ARC-007] 이름에 쉼표가 든 아티스트 집계** ([ARC-024](./ARC-024-top-artist-stats.md) 관련): 기록에 아티스트 이름 목록을 저장할지 확인 필요.
