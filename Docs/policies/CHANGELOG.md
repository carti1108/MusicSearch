# 정책 변경 이력 (CHANGELOG)

모든 정책의 제정, 수정, 폐기 이력을 시간순으로 기록합니다.

---

## 2026-12-26
- **`ARC-003`·`ARC-019`·`ARC-022`·`DIG-004`·`DIG-005`·`DIG-007` 근거 코드 갱신: 아카이브·크레이트 저장소 규칙(도메인 변환, 오류)이 iOS에서 Shared Data로 이동하고 iOS는 SwiftData 저장만 맡음(규칙 변경 없음)** ([ARC-003](./ARC/ARC-003-duplicate-save-and-unlimited-quota.md), [ARC-019](./ARC/ARC-019-album-track-archive-and-anchor.md), [ARC-022](./ARC/ARC-022-my-checklist.md), [DIG-004](./DIG/DIG-004-crate.md), [DIG-005](./DIG/DIG-005-discovery-path.md), [DIG-007](./DIG/DIG-007-sample-source-input.md))
- **`ARC-011`·`ARC-012` 근거 코드 갱신: 내보내기 규칙(ID 우선, 100곡 묶음, 실패 집계)이 iOS에서 Shared Domain으로 이동(규칙 변경 없음)** ([ARC-011](./ARC/ARC-011-spotify-exclusive-playlist-export.md), [ARC-012](./ARC/ARC-012-playlist-naming-and-batch-chunks.md))
- **`SET-002`·`SET-003` 근거 코드 갱신: 설정 화면의 읽기·저장을 UseCase로 감쌈(규칙 변경 없음)** ([SET-002](./SET/SET-002-music-app-selection.md), [SET-003](./SET/SET-003-appearance-mode.md))

## 2026-12-25
- **`MAP-002` 수정: 디깅 화면을 아카이브 탭 대신 지도 탭에 쌓고, 닫을 때 탭을 옮기지 않음. 새로 디깅하면 지도 탭의 기존 화면만 바꾸고 다른 탭은 유지(MAP-002-F)** ([MAP-002](./MAP/MAP-002-subgenre-crate-listening-and-archiving.md))
- **`DIG-003` 수정: 디깅·크레이트는 시작한 탭 안에 쌓임. 탭마다 독립이라 기록·세부장르에서 새로 시작하면 그 탭의 화면만 바꾸고 다른 탭은 미리듣기만 멈춤, 담은 곡에서 이어 디깅하면 그대로 쌓음(DIG-003-K)** ([DIG-003](./DIG/DIG-003-clue-digging-flow.md))
- **`COM-009` 수정: 탭을 옮기면 미리듣기를 계속 재생하고, 다른 탭에서 새로 디깅하면 정지(COM-009-M)** ([COM-009](./COM/COM-009-global-audio-preview.md))
- **`MAP-002` 수정: 지도에서 새로 디깅하면 열려 있던 디깅·크레이트 화면을 닫고 듣던 곡을 멈춤(MAP-002-F)** ([MAP-002](./MAP/MAP-002-subgenre-crate-listening-and-archiving.md), #110)
- **`MAP-001` 정리: 정책 개요의 표시 대상을 전체 세부장르로 맞춤(규칙 변경 없음)** ([MAP-001](./MAP/MAP-001-2d-spatial-genre-map.md), #110)
- **`MAP-002` 개정(폐기 → 확정): 장르 지도에서 고른 세부장르로 디깅 시작. 백엔드 크레이트 대신 iTunes Search로 발매를 찾고, 앨범 커버를 먼저 보여 눌러서 들춤, 무작위 순서, 추천 없음. 정책명 변경** ([MAP-002](./MAP/MAP-002-subgenre-crate-listening-and-archiving.md), #110)
- **`MAP-001` 수정: 세 위계 시트에 `여기서 디깅` 버튼, 곡을 들려주지 않는 범위를 지도와 시트로 한정** ([MAP-001](./MAP/MAP-001-2d-spatial-genre-map.md), #110)
- **`DIG-003` 수정: 장르 지도의 세부장르에서도 시작, 이때는 단서를 고르지 않고 커버를 넘김** ([DIG-003](./DIG/DIG-003-clue-digging-flow.md), #110)
- **`DIG-004` 수정: 아카이브 탭 상단에 곡 수 배지가 달린 크레이트 버튼(DIG-004-J)** ([DIG-004](./DIG/DIG-004-crate.md), #110)
- **`DIG-005` 수정: 장르 지도에서 시작한 발견 경로는 `장르 지도 → 세부장르`** ([DIG-005](./DIG/DIG-005-discovery-path.md), #110)
- **`DIG-006` 수정: 크레이트에 담은 곡은 발매·아티스트 ID가 있으면 연결을 건너뜀(DIG-006-G)** ([DIG-006](./DIG/DIG-006-release-linking.md), #110)
- **`COM-009` 수정: 다른 커버로 넘기면 미리듣기 정지(COM-009-M)** ([COM-009](./COM/COM-009-global-audio-preview.md), #110)
- **`OQ-DIG-009`·`OQ-DIG-010` 해소, `OQ-MAP-001`에서 옛 크레이트 문구 제외** ([open-questions.md](./open-questions.md), #110)
- **`DIG-003` 수정: 앨범 기록에서도 시작, 발매를 누르면 수록곡을 펼쳐 곡마다 미리듣기·담기, 실패·요청 한도 초과는 문구와 `다시 시도`, 0건은 빈 상태 문구** ([DIG-003](./DIG/DIG-003-clue-digging-flow.md), #124)
- **`DIG-006` 수정: 연결한 발매 ID와 함께 아티스트 ID도 기록에 저장** ([DIG-006](./DIG/DIG-006-release-linking.md), #124)
- **`COM-009` 수정: 디깅·크레이트의 곡 줄 미리듣기(COM-009-N)와 멈추는 때 추가** ([COM-009](./COM/COM-009-global-audio-preview.md), #124)
- **`ARC-020` 수정: 바뀐 내용이 있을 때 `여기서 디깅`을 눌러도 같은 확인 창** ([ARC-020](./ARC/ARC-020-editor-dismiss-confirmation.md), #124)
- **`OQ-DIG-005` ~ `OQ-DIG-007` 해소, `OQ-DIG-010` 등록: 크레이트를 여는 곳** ([open-questions.md](./open-questions.md), #124)
- **`DIG-006` 수정: 하나로 확실한 기준은 아티스트·앨범 이름이 같은 발매가 하나(대소문자·공백 무시), 후보가 없으면 아티스트 갈래만 빈 상태(DIG-006-F)** ([DIG-006](./DIG/DIG-006-release-linking.md), #119)
- **`OQ-DIG-001` 해소, `OQ-DIG-009` 등록: 크레이트에 담은 곡의 발매 연결** ([open-questions.md](./open-questions.md), #119)
- **`DIG-004` 수정: 이미 크레이트에 있는 곡은 처음 담은 항목과 발견 경로를 유지, 이미 기록한 곡도 담고 "기록됨"으로 표시** ([DIG-004](./DIG/DIG-004-crate.md), #118)
- **`DIG-005` 수정: 크레이트 항목·기록 상세에 읽기 전용 표시, 출발점 기록을 지우거나 고쳐도 담은 시점의 글자 유지** ([DIG-005](./DIG/DIG-005-discovery-path.md), #118)
- **`DIG-007` 수정: 샘플 원곡은 아티스트·곡 제목 두 칸(각 100자), 기록마다 하나, 곡·앨범 기록 모두** ([DIG-007](./DIG/DIG-007-sample-source-input.md), #118)
- **`ARC-001`·`ARC-014` 수정: 샘플 원곡 100자 초과 검사와 알럿 문구 추가** ([ARC-001](./ARC/ARC-001-new-track-input-validation.md), [ARC-014](./ARC/ARC-014-archive-system-alerts-and-texts.md), #118)
- **`OQ-DIG-002` ~ `OQ-DIG-004` 해소** (#118)
- **`SRC-013` 제정: 검색 화면 마이크 버튼으로 음악 인식(최대 15초), 후보에서 고른 곡으로 기록 시트 열기, 못 찾음·권한 거부·네트워크 실패 문구, 인식 기록 남기지 않음, 인식기가 없으면 버튼 숨김** ([SRC-013](./SRC/SRC-013-music-recognition.md), #116)
- **`ARC-003` 수정: 음악 인식 후보에서 고를 때도 같은 기록이 있으면 기존 기록을 엶(ARC-003-B)** ([ARC-003](./ARC/ARC-003-duplicate-save-and-unlimited-quota.md), #116)
- **`OQ-SRC-005` ~ `OQ-SRC-008` 등록: 음악 인식 진입 위치, 15초의 경계, 인식 기록, 카탈로그에 없는 곡** ([open-questions.md](./open-questions.md), #116)
- **`DIG-003` 제정: 저장한 곡 기록에서 시작하는 단서 디깅. 단서 갈래 3개(크레딧·다른 앨범·샘플 원곡), 발매는 무작위 순서, 추천 목록 없음** ([DIG-003](./DIG/DIG-003-clue-digging-flow.md), #109, #117)
- **`DIG-004` 제정: 크레이트(후보 칸)는 하나, 곡 수 제한·자동 삭제 없음, 기록하거나 직접 빼면 사라짐** ([DIG-004](./DIG/DIG-004-crate.md), #109, #117)
- **`DIG-005` 제정: 발견 경로는 바로 전 출발점과 단서 하나만 저장** ([DIG-005](./DIG/DIG-005-discovery-path.md), #109, #117)
- **`DIG-006` 제정: 디깅을 처음 시작할 때 외부 발매와 연결, 하나로 확실하면 자동·여러 개면 사용자 선택** ([DIG-006](./DIG/DIG-006-release-linking.md), #109, #117)
- **`DIG-007` 제정: 기록 시트에 샘플 원곡 칸, 자동 조회·LLM 없음** ([DIG-007](./DIG/DIG-007-sample-source-input.md), #109, #117)
- **`DIG-001`·`DIG-002` 폐기: `MusicDigging` 화면이 2026-12-12에 삭제됨, 추천 곡 연쇄 탐색은 `DIG-003`으로 대체** ([DIG-001](./DIG/DIG-001-seed-based-recursive-digging.md), [DIG-002](./DIG/DIG-002-digging-ui-texts-and-errors.md), #117)
- **`OQ-DIG-001` ~ `OQ-DIG-008` 등록: `#109`에서 정하지 않은 디깅 세부와 옛 디깅 뒷정리** ([open-questions.md](./open-questions.md), #117)
- **`ARC-011` 수정: [내보내기]에서 방식(Spotify, 목록 공유) 고르기, 목록 공유는 계정 없이 곡 목록 글을 시스템 공유 시트로 보냄. 정책명 변경** ([ARC-011](./ARC/ARC-011-spotify-exclusive-playlist-export.md), #112)
- **`ARC-013` 수정: 토큰 없음·플레이리스트 생성 실패로 작업 전체가 멈추면 완료 알럿 대신 실패 알럿** ([ARC-013](./ARC/ARC-013-export-progress-cancellation-results.md), #111)
- **`ARC-014` 수정: `내보내기 실패` 알럿 문구 추가** ([ARC-014](./ARC/ARC-014-archive-system-alerts-and-texts.md), #111)
- **`ARC-012` 수정: 더하지 못한 청크의 곡은 모두 실패 건수로 셈** ([ARC-012](./ARC/ARC-012-playlist-naming-and-batch-chunks.md), #111)
- **`OQ-ARC-005` 해소** (#111)

## 2026-12-16
- **`ARC-023` 수정: 기록 시트·길게 누르기 메뉴에 다른 앱에서 듣기(Spotify·Apple Music·YouTube Music·멜론) 추가** ([ARC-023](./ARC/ARC-023-listen-in-music-app.md))
- **`SET-003` 신설: 화면 모드(시스템 설정·라이트·다크)** ([SET-003](./SET/SET-003-appearance-mode.md), #105)
- **`ARC-008` 수정: 빈 보관함 화면 문구·[기록 추가] 버튼** ([ARC-008](./ARC/ARC-008-main-list-sorting-and-dashboard.md), #105)
- **`ARC-003` 수정: 검색 결과 하트 저장·삭제 토스트 문구** ([ARC-003](./ARC/ARC-003-duplicate-save-and-unlimited-quota.md), #105)

## 2026-12-15
- **`ARC-003` 수정: 곡은 앨범 이름까지 같아야 같은 기록(다른 앨범·라이브 앨범의 같은 제목 곡은 따로 기록)** ([ARC-003](./ARC/ARC-003-duplicate-save-and-unlimited-quota.md))
- **`ARC-024` 제정: 통계 탭에서 많이 들은 아티스트(참여 아티스트별, 곡·앨범 모두), 누르면 기록 목록 시트** ([ARC-024](./ARC/ARC-024-top-artist-stats.md), #82)
- **`ARC-008` 수정: 아카이브 홈 대시보드 카드 폐지, 총 기록 수·최빈 장르는 통계 탭 요약 줄로** ([ARC-008](./ARC/ARC-008-main-list-sorting-and-dashboard.md), #82)
- **`ARC-006` 수정: 폴더 상세에 아티스트 폴더 추가(통계 탭 전용)** ([ARC-006](./ARC/ARC-006-smart-folders-classification.md), #82)
- **`OQ-ARC-007` 등록: 이름에 쉼표가 든 아티스트가 통계에서 둘로 나뉨**
- **`MAP-001` 수정: 다크 모드 연보라 톤 폐지, 두 모드 모두 토큰 글자 단계 + 탭한 연결선·선택 테두리·점 번짐만 포인트 색(Visor Bronze)** ([MAP-001](./MAP/MAP-001-2d-spatial-genre-map.md), ADR-0024)
- **`COM-009` 수정: 기록 시트 30초 미리듣기 버튼(COM-009-L)·벗어나면 정지(COM-009-M) 추가, 실패 흔들림 제외, 아티스트 첫 이름만 비교** ([COM-009](./COM/COM-009-global-audio-preview.md), #101)
- **`REC-001-D` 폐기: MAP-002 폐기에 따라 크레이트 API와 코드 삭제** ([REC-001](./REC/REC-001-recommendation-engine.md))
- **`COM-008` 수정: `GENRE_NOT_FOUND` 폐기, 크레이트 항목 제외** ([COM-008](./COM/COM-008-bff-api-error-response.md))
- **`ARC-003`·`ARC-020`·`COM-005`·`COM-009` 수정: 적용 범위·문구에서 크레이트 제외, COM-005 BFF 경로에 곡 검색 추가** (ADR-0025)
- **`ARC-015` 수정: 기록 시트 장르 검색은 공백·하이픈을 무시하고 같음→시작→낱말 시작→포함 순으로 보임** ([ARC-015](./ARC/ARC-015-predefined-genres-metadata-scope.md))
- **`ARC-010` 수정: 외부 곡·앨범 검색 출처를 iTunes에서 백엔드 경유 Spotify로(각 20건, 10건×2페이지), 국가는 Spotify market** ([ARC-010](./ARC/ARC-010-search-debounce-and-query-limits.md), [ADR-0025](../adr/ADR-0025-spotify-search-via-backend-until-release.md))
- **`COM-009` 수정: 검색 결과(Spotify)에는 미리듣기가 없어 재생할 때 iTunes Search로 1회 조회** ([COM-009](./COM/COM-009-global-audio-preview.md), ADR-0025)
- **`COM-008` 수정: `SEARCH_UNAVAILABLE`(502) 추가, 검색 요청 검증 실패는 `INVALID_REQUEST`** ([COM-008](./COM/COM-008-bff-api-error-response.md), ADR-0025)
- **`OQ-COM-002` 등록: 배포 전 검색·인식을 MusicKit·ShazamKit으로 전환** (#98)
- **`ARC-023` 제정: 기록 시트·길게 누르기 메뉴에서 고른 음악 앱으로 듣기, ID 없으면 검색 링크** (#77)
- **`ARC-004` 수정: 수정 모드 시트 맨 아래 기록 삭제(확인 창)** (#77)
- **`ARC-005` 수정: 길게 누르기 메뉴 순서(듣기 위, 삭제 맨 끝), 시트 삭제만 확인 창** (#77)
- **`SET-002` 수정: 연관 정책에 ARC-023 (규칙 변경 없음)** (#77)
- **`ARC-022` 수정: 이름은 목록 줄에서 바로 쓰고 키보드 완료로 저장, 빈 이름은 닫기, 20자 안내 문구 추가**
- **`ARC-022` 제정: 내 체크리스트(설정 탭에서 관리, 개수 제한 없음, 기본 인트로·1분까지·끝까지), 곡 전개 평가 3개를 대체**
- **`ARC-002` 수정: 평가 3요소를 체크(기본 모두 꺼짐, ARC-022)로 대체**
- **`ARC-009` 수정: 곡 전개 평가 조건을 체크 조건(AND)으로 대체, 시트 구성에 태그·체크 명시**
- **`ARC-017` 수정: 태그 필터를 장르·체크 조건과 AND로 묶음(문구 정정)**
- **`ARC-019` 수정: 앨범 발매 형태(싱글·EP·정규) 추가, 이름 접미사·곡 수로 자동 추정, 기록 시트에서 고치기** (#80)
- **`ARC-009` 수정: 종류가 앨범일 때 발매 형태 필터(여러 개 고르면 OR)** (#80)
- **`ARC-002` 수정: 앨범 유형 기본값 '정규'·'기타' 삭제, 발매 형태는 ARC-019를 따름** (#80)
- **`ARC-003` 수정: 같은 기록 비교에서 앨범 제목 끝의 ' - Single', ' - EP'를 뗌** (#80)

## 2026-12-14
- **`SET-001` 수정: 설정을 탭바 세 번째 탭으로 두고, 연결 시 닉네임과 흑백 '연결됨' 표시, 닉네임 조회 실패는 '연결됨'만 표시** (#59)
- **`SET-002` 근거 코드 갱신: 새 앱 셸 설정 화면 (규칙 변경 없음)** (#59)
- **`MAP-001` 수정: 전체 세부장르를 점으로, 대분류 이름·내 영역 연결선, 서버 좌표 비율 그대로, 원거리 탭 시트** (ADR-0024, #81)
- **`REC-001` 수정: 지역 이름 대분류 `kpop`·`jpop`을 `pop`에 합침(대분류 21개), 좌표 파일 해시가 장르 사전·가수 사전과 다르면 기동 실패** (#78)
- **`ARC-015` 이력: 지역 대분류 제거, 기존 기록 영향 없음** (#78)

## 2026-12-13
- **`REC-001` 수정: 2D 좌표를 장르 사전 생성 때 t-SNE로 미리 계산** (ADR-0023, #78)
- **`REC-001` 수정: 그래프 점수의 부모 공유 점수를 부모 가중치와 공유 비율로 계산** (#78)
- **`REC-001` 수정: 같은 뜻의 장르가 따로 있는 기존 장르는 그 장르의 별칭으로 합침** (#78)
- **`REC-001` 수정: 대분류에 `world`·`religious` 추가(23개), 음악이 아닌 장르는 장르 사전에서 제외** (#78)

## 2026-12-12
- **`REC-001` 수정: 장르 관계 출처에 MusicBrainz 덤프·Wikipedia 정보 상자 추가, 뿌리 장르도 상위 장르, 대분류는 속한 장르(없으면 뿌리)로, 출처 값 `wikipedia` 추가** (ADR-0022, #78)
- **`REC-001` 수정: 장르 사전을 MusicBrainz 장르 목록 + Wikidata 관계 + AI 보완으로 만들고(장르 사전 행 신설), 지도에 오르는 장르를 장르 사전 전체로, 가수 없는 장르는 그래프 점수만으로 유사도** (ADR-0021, #78)
- **`MAP-001` 수정: 지도는 내 영역과 인접 미개척만 그림(원거리·전체 맵 삭제, 0건이면 안내만), 좌표는 그리는 장르끼리 순위 펴기, 인접 시트는 연결된 내 장르만, More·들어보기 삭제** (#78)
- **`MAP-002` 폐기: 지도에서 곡을 추천하지 않음, 크레이트 진입 삭제** (#78)
- **`ARC-003` 수정: 같은 곡 중복 저장 허용 → 같은 기록(종류+제목+아티스트, 대소문자·공백 무시)은 하나만. 검색 고르기·저장·하트에서 기존 기록 열기, 검색 결과 하트 바로 저장, 기존 중복은 그대로 두고 최근 들은 기록을 엶. OQ-ARC-001 해소** (#71)
- **`MAP-002` 수정: 이미 아카이브에 있는 곡은 크레이트에서 채운 하트로 보이고 누르면 기존 기록을 엶(ARC-003-D)** (#71)

## 2026-12-11
- **`ARC-017` 수정: 편집 화면 태그 입력·정규화(`#`, 한글·영문·숫자·`_`, 20자, 대소문자 무시 중복), 미니 팝오버 보류, 필터 시트 다중 태그 AND, 폴더 태그 탭, 태그 관리 보류** (#69)
- **`COM-009` 수정: 롱프레스 Peek & Play(A)·학습 툴팁(D) 폐기, 재생 버튼 1탭만. 다른 앱 오디오 복귀(I), 백그라운드 재생·잠금화면 표시(J), 끼어들기 정지(K) 추가** (#45)
- **`MAP-002` 수정: 크레이트 롱프레스 재생 삭제, 닫으면 정지·앱을 벗어나면 계속 재생** (#45)
- **`MAP-002` 수정: 재생 중 곡을 넘기면 도착한 곡을 이어 재생, 30초가 끝나면 정지하고 진행 바를 처음으로** (#45)
- **`MAP-002` 수정: 크레이트 하트로 기록 시트 없이 곡 바로 저장(다시 누르면 삭제), 청음은 컨트롤 바 재생 버튼 1탭 + 가운데 커버 롱프레스** (#45)
- `MAP-002` 근거 코드 갱신: 앨범 경로 제거, 기록한 곡 제외, iOS 크레이트 화면 (규칙 변경 없음, #45)
- **`MAP-001` 수정: 시트 헤더 고정, 내 영역 위계 문구 `기록 n곡`** (#45)
- **`MAP-001` 수정: 내 영역 버튼 이름 More, 기록 목록 맨 아래에 둠** (#45)
- **`MAP-001` 수정: 내 영역 시트는 저장한 기록 목록(최근 순, 탭하면 수정 화면)과 More 버튼, 내 기록 보기 버튼 삭제** (#45)
- **`MAP-001` 수정: 세부장르 탭을 말풍선에서 하단 시트로 되돌림, 시트에 위계·내 영역 대표작·인접 근거와 위계별 버튼** (#45)
- **`MAP-002` 수정: 진입은 하단 시트, 기록 건수·대표작·인접 근거는 크레이트 위쪽에서 지도 시트로 옮김** (#45)
- **`MAP-002` 수정: 크레이트는 곡만 보임(앨범 표시·편입 제외), 내 영역 크레이트는 곡으로 기록한 곡만 뺌** (#45)

## 2026-12-10
- **`MAP-001` 수정: 세부장르 탭을 글자 옆 말풍선 버튼으로(내 영역: 내 기록 보기·더 들어보기, 미개척: 들어보기), 내 영역 굵게·미개척 흐리게** (#45)
- **`MAP-002` 수정: 말풍선 진입 경로, 내 영역 크레이트는 기록한 작품 제외·기록 건수와 대표작 표시** (#45)
- **`MAP-001` 수정: 보기 범위 전환(전체 맵 / 내 주변만)을 화면에서 뺌, 늘 전체 맵 (도메인 유지)** (#44)
- **`ARC-002`·`ARC-009` 수정: 곡 전개 평가 화면 입력·필터 보류 (데이터와 도메인 조건은 유지, 태그 고도화 때 재검토)** (#44)

## 2026-12-08
- **`ARC-015` 수정: 화면 표기를 세부장르에서 장르로 통일 (정책·코드 용어는 유지)** (#44)
- **`ARC-002`·`ARC-009` 수정: 곡 전개 평가 입력을 토글에서 칩 3개로 변경 (값·필터 조건 규칙 변경 없음)** (#44)
- **`MAP-001` 수정: 표시 좌표를 x·y 각각 순위로 펴서 지도 전체에 고르게 그림(순서 유지, 거리 비율은 보존하지 않음)** (#44)
- **`MAP-001` 수정: 처음 위치를 기록이 가장 많은 내 영역 세부장르로(같으면 최근 청취, 없으면 지도 가운데), 겹친 글자는 밀어내 모두 보이게. iOS 내 영역 큰 단계 글자 36 → 42pt** (#44)
- **`MAP-001` 구현 근거 코드·검증 방법 갱신: iOS 지도 화면(`MusicSearch/Screens/Sources/GenreMap`)·앱 내장 지도 파일(`BundledGenreMap`), 비고에 iOS 글자 크기 기록 (규칙 변경 없음)** (#44)
- **`ARC-021` 신규 제정: 아카이브 홈 보기 방식 — 캐러셀(기본)·리스트·앨범 벽, 고른 보기는 기기에 저장. `ARC-005`에 캐러셀·앨범 벽의 길게 눌러 삭제 추가**
- **`ARC-009` 수정: 홈 칩 줄 폐지 — 종류·세부장르를 필터 시트로 옮기고 초기화 추가, 시트 높이 중간·전체, 필터가 걸리면 필터 버튼 채움. `ARC-019` 종류 전환 위치를 필터 시트로**
- **`ARC-019` 수정: 기준점(Anchor) 폐지 — 지정 토글·★ 필터 삭제. `MAP-001` 기준점 굵게 규칙 삭제, 시트 대표작은 평점 최고(같으면 최근 청취)로 자동 선정**

## 2026-12-07
- **`ARC-004` 수정: 외부 음원 검색 버튼을 기록 시트에서 없앰 — 검색은 홈 ＋ → 곡·앨범 검색에서 먼저 하고, 고른 작품으로 채운 시트를 연다 (#43, HIG 점검)**
- **`ARC-020` 신규 제정: 기록 시트 닫기 확인 — 처음 연 상태에서 바뀐 내용이 있으면 ✕·쓸어내리기 때 저장·변경 내용 버리기·계속 편집 확인 창. `ARC-014`에 문구 추가 (HIG 점검)**
- **`ARC-004`·`005`·`006`·`007`·`009`·`013`·`014`·`019` 구현 근거 코드 갱신: iOS 화면(`MusicSearch/Screens`) — UIKit 셸 위 SwiftUI 아카이브·폴더·상세·기록·검색 화면 (규칙 변경 없음)** (#43)
- **`ARC-003`·`011`·`019`, `MAP-001`, `SET-002` 구현 근거 코드·검증 방법 갱신: iOS 플랫폼 포트(`MusicSearch/Platform`) — SwiftData V2 스키마·이전·저장소, Spotify 내보내기·연결 어댑터, 장르 맵 파일 캐시, 음악 앱 선택 어댑터 (규칙 변경 없음)** (#43)
- **1차 화면 설계 확정에 따른 규칙 변경 ([화면 명세](../design-system/screens.md)): `MAP-001` 내 영역 글자 크기 3단계·기준점 굵게, `ARC-002` 평가 3요소를 곡 전개 평가(인트로 / 중반까지 / 끝까지 좋음)로 정정, `ARC-006` 장르별 폴더를 세부장르·표시 이름 기준으로, `ARC-009` 곡 전개 토글 3개·홈 칩 줄은 세부장르만, `ARC-017-C` 태그 필터를 필터 시트·내 태그 폴더로 이동** (#42)

## 2026-12-06
- **`ARC-004`·`ARC-007`·`MAP-001`·`MAP-002` 구현 근거 코드·검증 방법 갱신: Shared Root 조립(탭, 폴더 쌓기, 기록 화면 모달, 아카이브에서 보기, 크레이트 → 미리 채운 기록, 저장 뒤 갱신) (규칙 변경 없음)** (#41)
- **`MAP-001`·`MAP-002` 구현 근거 코드·검증 방법 갱신: Shared 장르 맵·크레이트 화면, 판정 묶음·크레이트 조회 유스케이스, 크레이트에서 미리 채운 기록 시트. 비고에 시트 내용 해석과 미리 채우는 범위 기록, 로딩 실패 문구는 `OQ-MAP-001`로 등록. `MAP-002` 대상 모듈 경로 정정 (규칙 변경 없음)** (#41)
- **`ARC-001`·`002`·`004`·`015`·`019` 구현 근거 코드·검증 방법 갱신: Shared 기록 화면(ArchiveEditor), `ArchiveItemDraft`, 저장·장르 제안·앨범 수록곡 유스케이스. 비고에 Shared 미적용 항목(커버 5MB)과 정책에 없는 동작(저장 실패 문구, 제안 실패 시 무알럿) 기록 (규칙 변경 없음)** (#41)
- **Shared 모듈 구조 전환([ADR-0019](../adr/ADR-0019-shared-microfeature-clean-architecture-layout.md))에 따라 구현 근거 코드 경로 갱신: `ARC-005`~`014`·`019`, `MAP-001`, `COM-008`. `COM-008` 검증 방법에 `BackendClientTests` 추가 (규칙 변경 없음)**

## 2026-12-05
- **`ARC-005`·`006`·`007`·`008`·`009`·`011`·`012`·`013`·`014`·`019` 구현 근거 코드·검증 방법 갱신: Shared 아카이브 메인·스마트 폴더·폴더 상세 Interactor. `ARC-008` 비고에 최빈 장르 동률 해석 추가 (규칙 변경 없음)** (#41)
- **`ARC-010` 구현 근거 코드·검증 방법 갱신: Shared 검색 화면 Interactor(디바운스 500ms, 0건·실패 안내 문구)와 검색 유스케이스 (규칙 변경 없음)** ([ARC-010](./ARC/ARC-010-search-debounce-and-query-limits.md), #41)

## 2026-12-04
- **`ARC-010`·`COM-008`·`MAP-001` 구현 근거 코드 갱신: Shared 음악 카탈로그 포트와 iTunes 구현, 백엔드 클라이언트, 맵 로딩·폴백 (규칙 변경 없음)** (#40)
- **`ARC-010` 개정: 스토어 국가가 400이거나 0건이면 US로 1회 재검색 (kr 스토어는 항상 0건)** ([ARC-010](./ARC/ARC-010-search-debounce-and-query-limits.md), #40)
- **`MAP-001` 구현 근거 코드 갱신: `Shared/Core` 3단계 위계 판정. 인접 판정 방향(한 방향)·아카이브 0건 처리 해석을 비고에 명시 (규칙 변경 없음)** ([MAP-001](./MAP/MAP-001-2d-spatial-genre-map.md), #39)
- **`ARC-019` 구현 근거 코드 갱신: `Shared/Core` `ArchiveItem` 모델·필터·저장소 포트 (규칙 변경 없음)** ([ARC-019](./ARC/ARC-019-album-track-archive-and-anchor.md), #38)
- **`SRC-005`·`SRC-007` 폐기: 외부 검색을 iTunes Search 단일 출처로 전환하고 Last.fm 제거** ([SRC-005](./SRC/SRC-005-search-source-fallback.md), [SRC-007](./SRC/SRC-007-lastfm-pagination-dummy-filter.md), [ADR-0018](../adr/ADR-0018-client-itunes-search-and-remove-lastfm.md))
- **`ARC-010` 개정: 외부 검색 출처를 iTunes로, 앨범 검색(20건, lookup으로 수록곡)과 스토어 국가(기기 지역, 미지원 시 US) 추가** ([ARC-010](./ARC/ARC-010-search-debounce-and-query-limits.md), ADR-0018)
- **`COM-005` 개정: Last.fm·OpenWeatherMap 키 항목 삭제, 적용 경로를 현재 BFF 기준으로 정정, 잔존 자격증명을 Spotify로 한정** ([COM-005](./COM/COM-005-external-api-credential-hiding.md), ADR-0018)
- **`COM-009` 개정: 차트 전용 규칙(B·C) 삭제, 툴팁 위치를 검색·크레이트로, 미리듣기 URL 출처(COM-009-H) 추가, 없는 구현 근거 코드 정정** ([COM-009](./COM/COM-009-global-audio-preview.md), ADR-0018)
- **`SRC-006` 개정: 보강 폴백에서 Last.fm 제거. `SRC-003`·`SRC-008`·`SRC-011`의 폐기 정책 링크·비고 정리** ([SRC 가이드](./SRC/README.md), ADR-0018)
- **미해결 안건 정리: `OQ-SRC-002`·`OQ-SRC-003` 해결로 삭제, `OQ-COM-001` 내용 갱신** ([open-questions](./open-questions.md))
- **`REC-001-E` 개정: 장르 제안의 카탈로그 곡→앨범 매칭, 사전 세부장르 0개면 다음 단계, iTunes 실패 시 빈 목록 200, 응답 필드** ([REC-001](./REC/REC-001-recommendation-engine.md), #26)
- **`COM-008` 개정: `INVALID_REQUEST`에 장르 제안 입력 오류와 본문 JSON 형식 오류 추가** ([COM-008](./COM/COM-008-bff-api-error-response.md), #26)
- **`REC-001-D` 개정: 크레이트 곡 소속 규칙과 대표 앨범 최대 10건(크레이트 순서, 앨범 없는 곡 제외)** ([REC-001](./REC/REC-001-recommendation-engine.md), #25)
- **`COM-008` 개정: `GENRE_NOT_FOUND`(404) 추가, `INVALID_REQUEST`·`TRACKS_UNAVAILABLE`에 크레이트 조건 추가** ([COM-008](./COM/COM-008-bff-api-error-response.md), #25)
- **`REC-001` 개정: 카탈로그 곡에 앨범 id·제목 저장, 같은 곡이면 처음 저장된 앨범 유지** ([REC-001](./REC/REC-001-recommendation-engine.md), #24)
- **`REC-001-G` 신설: 디깅 유사도 장르 0.75 + 연결망 0.25(무드 제거), 가수 사전 vibe 폐기** ([REC-001](./REC/REC-001-recommendation-engine.md), #23)
- **`COM-008` 개정: 날씨 API 제거로 `INVALID_COORDINATE`·`WEATHER_UNAVAILABLE` 폐기** ([COM-008](./COM/COM-008-bff-api-error-response.md), #23)
- **`REC-001-B` 수치 확정: 장르 맵 유사도 0.40 그래프(1.0/0.6/0.3) · 0.40 공출현(Jaccard) · 0.20 연결망, 활성 세부장르(가수 1명 이상), Classical MDS −1~1 좌표, `neighborIds` 상위 6개** ([REC-001](./REC/REC-001-recommendation-engine.md), [MAP-001](./MAP/MAP-001-2d-spatial-genre-map.md))

## 2026-12-03
- **`CHT-001`~`CHT-012` (12건) · `WTR-001`~`WTR-011` (11건) 폐기**: 아카이브 중심·능동 취향 심화 컨셉 피벗으로 대중 차트 및 날씨·무드 기반 추천 전면 제거 ([ADR-0014](../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md)). `OQ-CHT-001`~`003`, `OQ-WTR-001`·`002`·`005` 종료 처리.
- **`REC-001` 개정: 날씨·무드 규칙 제거, 순수 다계층 장르 그래프 + 아티스트 공출현 기반 2D 좌표·크레이트·세부장르 제안 엔진으로 전환** ([REC-001](./REC/REC-001-recommendation-engine.md), [ADR-0014](../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md))
- **`ARC-015` 개정: 13종 평면 장르 폐기 → 백엔드 다계층 세부장르 ID 체계 통일 및 서버 자동 제안·사용자 확정** ([ARC-015](./ARC/ARC-015-predefined-genres-metadata-scope.md))
- **`ARC-019` 신설: 앨범-트랙 연결 아카이빙, 기준점(Anchor), 홈 탭 승격 및 Cold Start 직접 심기** ([ARC-019](./ARC/ARC-019-album-track-archive-and-anchor.md), [ADR-0015](../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md))
- **`MAP-001`·`MAP-002` 신설: EverySound식 2D 공간 타이포그래피 장르 맵(3단계 위계) 및 세부장르 크레이트 30초 청음·편입** ([MAP-001](./MAP/MAP-001-2d-spatial-genre-map.md), [MAP-002](./MAP/MAP-002-subgenre-crate-listening-and-archiving.md), [ADR-0014](../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md), [ADR-0015](../adr/ADR-0015-album-track-archive-and-zero-cost-playback.md))
- **`ADR-0016` 기록: `carti-RIBs-Swift` 기반 크로스플랫폼 공유 스택 전환(iOS SwiftUI·UIKit 적재적소 혼용, Web/Android 확장 구조) 및 `Back/` 슬림화** ([ADR-0016](../adr/ADR-0016-carti-ribs-swift-multiplatform-stack-and-slim-backend.md))

## 2026-10-27
- **`WTR-011` 수정: Spotify 가수명 비교 폐기, 0건일 때 제목 꼬리 떼고 1회 재검색** ([WTR-011](./WTR/WTR-011-spotify-metadata-enrichment.md)) — 한글·일본어 가수명과 Spotify 영문명이 달라 맞는 곡을 버리던 문제(이미지 누락 39곡 중 28곡).
- **`WTR-005` 수정: iOS가 `link`로 전환해 응답에서 `spotifyUrl` 삭제, 디깅 iOS 전환 완료(#7)** ([WTR-005](./WTR/WTR-005-track-fetch-and-metadata-enrichment.md)) — `SET-002`·`DIG-001`·`CHT-010` iOS 근거 코드 갱신, `OQ-COM-001`에서 디깅 제외.
- **`SET-002` 신설: 곡을 열 음악 앱 선택** ([SET-002](./SET/SET-002-music-app-selection.md), [ADR-0013](../adr/ADR-0013-music-app-links-and-optional-artwork.md)) — Spotify·Apple Music, 기본 Spotify, 로그인 불필요, 요청마다 `app`.
- **`WTR-011` 개정: 곡 이미지·링크 보강을 고른 앱 기준으로** ([WTR-011](./WTR/WTR-011-spotify-metadata-enrichment.md)) — 이미지는 선택 값(못 찾은 곡도 응답, 대상 20곡), 곡 링크와 검색 링크, 앱별 어댑터와 끄기 설정. `WTR-005`(app·link 스키마), `WTR-006`(키에 앱, 날씨 v3·디깅 v2), `DIG-001`, `COM-008`, `CHT-010` 함께 수정.
- **`REC-001` 수정: 후보 100곡은 가수당 5곡까지, 가수 사전 스토어에서 kr 제외** ([REC-001](./REC/REC-001-recommendation-engine.md)) — 1차 적재 측정에서 디깅이 10~14곡에 그치고 iTunes kr 스토어 곡 검색이 0건으로 확인됨.
- **`REC-001` 수정: 카탈로그를 iTunes 스토어별 수집 + 가수 사전으로** ([REC-001](./REC/REC-001-recommendation-engine.md), [ADR-0012](../adr/ADR-0012-itunes-catalog-and-curated-music-dictionary.md)) — Discogs·MusicBrainz 폐기, 가수 장르를 곡 기본 장르로 허용, `vibe:*` 태그, 디깅 연결망 점수(0.55/0.25/0.20), 시드 해석에 가수 사전·iTunes 실시간 조회, 차트 밖 인기도는 iTunes 순서.
- **`WTR-004` 수정: 기온 구간 4개, 음수 가중치 허용 후 0 클램프** ([WTR-004](./WTR/WTR-004-weather-to-mood-tag-random-mapping.md))

## 2026-10-26
- **`REC-001` 수정: 카탈로그 정제 강화** ([REC-001](./REC/REC-001-recommendation-engine.md)) — 영상 전용·비음악·시험용 발매 제외, 정식 유통 흔적 없는 곡·데모 전용 곡 제외, 영상 부록 제목 제외, 표시 제목은 가장 깔끔한 제목.
- **`WTR-011`·`WTR-005`·`DIG-001` 수정: 후보 30곡 보강, Spotify에서 찾지 못한 곡은 응답에서 제외(응답 시점만), 전부 실패 시 원본 20곡** ([WTR-011](./WTR/WTR-011-spotify-metadata-enrichment.md))
- **`COM-008` 수정: INVALID_REQUEST에 디깅 시드 누락·공백·200자 초과, TRACKS_UNAVAILABLE을 자체 엔진 기준으로** ([COM-008](./COM/COM-008-bff-api-error-response.md))
- **#14 전환 완료**: REC-001·WTR-004/005/006/010의 근거 칸을 실제 파일로 채우고 "전환 후 적용" 비고 삭제 (규칙 변경 없음). DIG-001의 iOS 전환(#7) 비고는 유지.
- **`REC-001` 수정: 가져오기에서 곡이 아닌 제목(Bonus Tracks, Disc 1, Intro 등) 제외** ([REC-001](./REC/REC-001-recommendation-engine.md))
- **`REC-001` 수정: Discogs 선택 기준에 공식 발매만·아티스트당 상위 100곡 추가, 실린 발매 수를 인기도로** ([REC-001](./REC/REC-001-recommendation-engine.md))
- **`REC-001` 수정: Discogs 동명이인 구분 번호까지 비교** ([REC-001](./REC/REC-001-recommendation-engine.md)) — 번호가 붙은 아티스트는 시드에 `이름 (번호)`로 적었을 때만 채택.
- **`REC-001` 수정: 카탈로그 기본 수집원을 Discogs 공식 덤프(CC0) 일괄 적재로** ([REC-001](./REC/REC-001-recommendation-engine.md), [ADR-0011](../adr/ADR-0011-discogs-dump-catalog-import.md))
  - 선택 기준은 시드 아티스트(교체 가능한 규칙), 가져오기는 수동, 덤프 앞 N개만 읽는 빠른 확인 모드.
  - 기존 API 수집(Apple 차트·iTunes·MusicBrainz)은 보조·수동으로, 기동 시·주간 자동 수집은 기본 꺼짐.
  - 장르 직접 지정 표에 적은 곡이 카탈로그에 없으면 새 곡으로 추가.
- **`REC-001` 수정: 초기 카탈로그 약 5만 곡 → 약 8천 곡 (iTunes 아티스트당 10곡)** ([REC-001](./REC/REC-001-recommendation-engine.md))
  - 초기 적재 약 2일 → 약 10시간. 동작을 확인한 뒤 설정값으로 확장한다.
- **`REC-001` 수정: 장르 출처에서 아티스트 장르 제거, 장르 직접 지정 표(`track-genres.json`) 추가** ([REC-001](./REC/REC-001-recommendation-engine.md))
  - 장르 순서: 직접 지정 → MusicBrainz 곡 장르 → Apple 장르. 대분류는 수동 매핑(MusicBrainz API는 장르 상하위 관계를 주지 않음).
  - 디깅 시드 해석: 카탈로그 일치 곡 → 직접 지정 → MusicBrainz 곡 장르 실시간 조회(재시도 없음) → 실패.

## 2026-10-25
- **`REC-001` 전면 개정: 백엔드 내장·곡 메타데이터 기반 자체 추천 엔진, Last.fm 폴백 폐기** ([REC-001](./REC/REC-001-recommendation-engine.md), [ADR-0010](../adr/ADR-0010-in-backend-metadata-recommendation-engine.md), carti1108/MusicSearch#14)
  - 장르 2단 분류·무드 벡터 코사인, λ 0.35 유지, 날씨 무드는 규칙 표(LLM 기본값 아님), 상위 100곡 가중 무작위·아티스트당 2곡, 시드 해석 순서, 카탈로그 수집 규칙(Apple 차트·iTunes, MusicBrainz 장르, 주 1회, 해외 70% 이상).
  - FastAPI 로컬 서버, Gemini 무드 증폭, iOS 1.5초 Last.fm 폴백(이전 REC-001-D) 폐기. OQ-REC-001·002 정리.
- **`WTR-004` 개정: 태그 무작위 매핑 → 날씨 상태·기온·시간대 무드 규칙 표** ([WTR-004](./WTR/WTR-004-weather-to-mood-tag-random-mapping.md)). OQ-WTR-003 해소.
- **`WTR-005` 개정: 3단계를 Last.fm 조회 → 자체 카탈로그 추천으로, 이미지 폴백에서 Last.fm 제거** ([WTR-005](./WTR/WTR-005-track-fetch-and-metadata-enrichment.md))
- **`WTR-006` 개정: 디깅 캐시 규칙 추가 (`curation:similar:v1:{정규화 시드 키}`, 날씨와 같은 TTL·fail-open)** ([WTR-006](./WTR/WTR-006-cache-policy-and-no-auto-refresh.md))
- **`WTR-010` 개정: Last.fm 곡 정제 → 추천 곡 식별자 규칙 (ISRC 우선 id, 정규화 키)** ([WTR-010](./WTR/WTR-010-lastfm-track-normalization-and-identity.md))
- **`DIG-001` 개정: 유사곡 출처를 백엔드 `GET /api/v1/curation/similar`로 명시 (iOS 전환은 #7)** ([DIG-001](./DIG/DIG-001-seed-based-recursive-digging.md))
  - 위 6건은 #14 전환 후 적용. 그 전까지 코드는 Last.fm 경로로 동작.
- **`SRC-009` 수정: 검색창 형태를 시스템 검색바로 되돌림** ([SRC-009](./SRC/SRC-009-search-ui-texts-and-errors.md), [ADR-0009](../adr/ADR-0009-system-chrome-platform-native.md))
  - 문구는 그대로, 형태 칸 'UISearchBar 텍스트필드' → '시스템 검색바(UISearchController)'.
- **`CHT-012`·`WTR-008`·`SRC-009`·`SET-001`·`DIG-002` 근거 코드 위치 갱신** (디자인 시스템 이전, 규칙 변경 없음)
  - CHT-012는 주요 값 줄을 이전 후 값(48·28·32·2줄)으로 맞추고 '이전 후 적용' 비고를 적용 완료로 바꿈.

## 2026-10-24
- **`CHT-012`·`COM-009` 수정: 디자인 시스템 컴포넌트 값으로 갱신 (이전 후 적용)** ([CHT-012](./CHT/CHT-012-rank-list-cell-layout-truncation.md), [COM-009](./COM/COM-009-global-audio-preview.md))
  - 순위 리스트 셀: 썸네일 48, 순위 최소 폭 28, 등락 32 가운데 정렬, 행 안쪽 여백 8/12, 접근성 글자 크기 2줄.
  - 미리듣기 미지원 토스트 노출 1.5초 → 2.5초.
- **`SRC-011` 수정: 검색 결과 행을 `DSTrackRow` regular 기준으로 갱신** ([SRC-011](./SRC/SRC-011-search-cell-layout-prefetching.md))
  - 앨범 아트 60x60(r12) → 56x56(r8), 셀 최소 높이 80 → 88, 셀 상하 마진 6 → 4, 행 안쪽 여백 12 추가. 프리페칭은 그대로.
- **`ARC-007` 근거 코드 위치 변경: 폴더 나누기를 `ArchiveRepository` 기본 구현으로 이동** ([ARC-007](./ARC/ARC-007-year-folder-hierarchical-drilldown.md))
  - 규칙 변경 없음. 연·월·주차는 기기 달력과 무관하게 그레고리력 기준.

## 2026-10-22
- **`REC-001` 신설: 자체 음악 추천 알고리즘 및 무중단 폴백 정책 ([REC-001](./REC/REC-001-recommendation-engine.md))** (carti1108/MusicSearch#9)
  - 다차원 무드/세부장르 태그 벡터 코사인 유사도 및 신선도 보정(Novelty 감쇄) 추천 알고리즘 규격화.
  - Gemini Flash Free API 기반 날씨·문맥 무드 증폭 파이프라인 수립.
  - 1.5초 타임아웃 및 로컬 서버 미구동 시 Last.fm API로의 투명한 무중단 Fallback 규정.
  - [ADR-0003](../adr/ADR-0003-custom-recommendation-engine.md) 아키텍처 결정 기록 수립 (Python FastAPI + SQLite 로컬 DB).
- **`COM-009` 신설: 전역 음악 미리듣기 및 오디오 세션 정책 ([COM-009](./COM/COM-009-global-audio-preview.md))** (carti1108/MusicSearch#10)
  - Apple iTunes Search API 연동을 통한 30초 고음질(256kbps m4a) 스트리밍 규격화.
  - 롱프레스(≥0.25초) Peek & Play 제스처 및 손 뗄 시 즉시 페이드아웃 정지 인터랙션 확립.
  - 단일 세션 오디오 배타성(`AVAudioSession.Category.playback`) 및 무음 모드 소리 출력 보장.
  - 최초 진입 1회 툴팁 학습 가이드 및 음원 미지원 시 도리도리(Shake)+토스트 예외 피드백 규정.
  - [ADR-0004](../adr/ADR-0004-global-audio-preview-and-itunes-search-api.md) 아키텍처 결정 기록 수립.
- **`ARC-016`, `ARC-017` 신설: 전역 무충돌 원터치 보관 및 자유 커스텀 태그 시스템 ([ARC-016](./ARC/ARC-016-no-collision-one-touch-bookmark.md), [ARC-017](./ARC/ARC-017-custom-tagging-system.md))** (carti1108/MusicSearch#11)
  - 카드 뷰 더블탭(0.35s) 및 리스트 좌측 스와이프를 통한 0.1초 즉시 보관 UX 규격화.
  - 단일탭(딥링크/디깅), 롱프레스(COM-009 미리듣기), 더블탭(보관) 3대 제스처 배타적 공존 확립.
  - 미리듣기 직후 2초 노출 후 소멸하는 시간차 순차 온보딩 넛지 도입.
  - 13개 고정 장르 폐지 및 무제한 `#` 커스텀 해시태그 체계 수립, 메인 가로 스크롤 태그 바 및 스마트 폴더(`FolderType.custom`) 연계.
  - [ADR-0005](../adr/ADR-0005-custom-tags-and-no-collision-bookmark.md) 아키텍처 결정 기록 수립 및 `OQ-ARC-003` 해결 완료 처리.
- **`ARC-018` 신설: 보관함 클라이언트-서버 동기화 정책 ([ARC-018](./ARC/ARC-018-archive-client-server-sync.md))** (carti1108/MusicSearch#12)
  - Local-First 즉시성 원칙, LWW(Last-Write-Wins) 충돌 해결, Soft Delete(30일 톰스톤 보존), 최초 계정 연동 시 일괄 업로드(Bulk Sync) 규격화.
  - [ADR-0006](../adr/ADR-0006-local-first-archive-sync.md) 연계 및 영구 저장소(PostgreSQL) 도입 근거 수립.
  - 자체 추천 엔진([REC-001](../REC/REC-001-recommendation-engine.md)) 유저 선호 데이터 수집 파이프라인 연계.

## 2026-10-18
- **iOS 날씨 추천 BFF 연동 반영 (규칙 변경 없음, 근거 코드 정정)** (carti1108/MusicSearch#2)
  - `WTR-002`, `WTR-003`, `WTR-004`, `WTR-005`, `WTR-006`, `WTR-007`: 삭제된 iOS 코드(`WeatherAPI` 직접 호출, `WeatherDTO`, `WeatherTagMapper`, `FetchCurrentWeatherUseCaseImpl`) 참조를 새 BFF 연동 코드로 교체. `WTR-004`는 적용 범위에서 iOS 제외.
  - `COM-005`, `OQ-COM-001`: 앱에서 `OPENWEATHERMAP_API_KEY` 주입 제거 완료.
- **검증 반영과 정정 (규칙 변경 없음)**
  - `WTR-006`: 진짜 Redis 컨테이너 기반 통합 테스트와 실제 호출 수동 확인을 검증 방법에 기입, 낡은 `v1` 표기 정정.
  - `COM-005`, `OQ-COM-001`, `ADR-0001`: 미이관 경로에서 앱에 남는 자격증명을 Spotify뿐 아니라 **Last.fm까지** 정정(검색·차트·디깅 사용). 날씨 키(`OPENWEATHERMAP_API_KEY`)만 iOS 연동 후 제거 가능.
- **`WTR-011` 개정: 가수 매칭을 주 가수명 기준으로 개선**
  - 원본 가수 표기에서 `feat.`, `ft.`, `featuring`과 그 뒤를 제거한 값으로 Spotify 가수 목록과 비교. 별칭 차이는 오탐 방지를 위해 허용하지 않음.

## 2026-10-17
- **ADR-0002 신설** ([ADR-0002](../adr/ADR-0002-ports-and-adapters-multi-module.md))
  - 포트-어댑터 구조 및 Gradle 멀티모듈(`:domain`, `:infrastructure`, `:api`, `:app`) 채택.
  - 정책 내용 변경 없음. `ADR-0001` 향후 과제에 ADR-0002 연결.
- **ADR-0002 구조 전환 반영 (규칙 변경 없음)**
  - `WTR-003`, `COM-005`, `COM-006`: 실제 클래스명, 구현 근거 코드, 검증 테스트 기입.
  - `WTR-010`: 적용 범위를 Last.fm 어댑터(`:infrastructure`)로 갱신.
- **`WTR-004` 개정: 천둥·안개 무드 태그 풀 추가**
  - 초기 등록 시 빠진 천둥(`rock, metal, dark ambient, storm`)·안개(`dream pop, shoegaze, ambient, electronic`) 행 추가 (iOS 기존 값 채택).
  - "기타 / 알수없음"을 `unknown`으로 명확화, 적용 범위에 BFF Last.fm 어댑터 추가.
  - iOS `WeatherTagMapper`의 이슬비·흐림·눈 풀은 정책 기준으로 수정 예정 (carti1108/MusicSearch#1).
- **Last.fm 어댑터 구현 반영 (규칙 변경 없음)**
  - `WTR-004`, `WTR-010`: BFF 근거 코드(`LastFmTagMapper`, `LastFmTrackNormalizer`, `LastFmTrackRecommender`)와 검증 테스트 기입. 결정적 해시는 이름 기반 UUID로 구현.
- **Spotify 보강(Phase 3-4) 정책 보강**
  - `COM-007` 신설: 서버 Spotify 앱 토큰 관리 (메모리 보관, 만료 60초 전 갱신, 동시 갱신 1회, 401 시 1회 재발급 후 재시도).
  - `WTR-011` 신설: Spotify 메타데이터 보강 규칙 (쿼리 형식, 가수 일치 검증, 채울 필드, 보강 단계 3초 상한, 곡 단위 실패 시 원본 유지).
  - `WTR-005` 개정: WTR-011, COM-007 연결.
  - `COM-006` 개정: 401 재시도 예외(COM-007), 보강 단계 3초 상한(WTR-011) 명시.
  - 총 정책 수 58건 ➔ 60건 (`COM` 6건 ➔ 7건, `WTR` 10건 ➔ 11건).
- **Spotify 보강 구현 반영 (규칙 변경 없음)**
  - `COM-007`, `WTR-011`: BFF 근거 코드(`SpotifyTokenProvider`, `TrackMetadataEnricher`, `SpotifyMetadataEnricher`)와 검증 테스트 기입.
- **캐시(Phase 4) 정책 보강**
  - `WTR-006` 개정: 격자 반올림 세부(십진 문자열 기준, 0에서 먼 쪽, 음수 대칭)와 키 표기(소수점 2자리, -0.00 통일), 키 형식 버전 `v1`, Redis 장애 시 fail-open과 명령 타임아웃 0.5초, 보강 0곡 결과 TTL 5분, NaN·무한대 입력 거부, 적용 범위를 ADR-0002 구조로 갱신.
  - `WTR-011` 개정: 보강 0곡 결과의 캐시 TTL 5분 연결.
  - `ADR-0001`: 트레이드오프에 fail-open 추가.
- **캐시와 파이프라인 구현 반영 (규칙 변경 없음)**
  - `WTR-006`, `WTR-005`: BFF 근거 코드(`GridCoordinate`, `CurateMusicForWeatherUseCase`, `RedisCurationCache`, `CachedCurationV1`)와 검증 테스트 기입. Redis 연결 타임아웃도 0.5초로 둠.
- **API(Phase 5) 정책 보강**
  - `COM-008` 신설: BFF API 에러 응답 규격 (본문 `{code, message}`, 400/404/502/500 매핑, 내부 정보 미노출).
  - `WTR-005` 개정: 요청과 응답 스키마 명시 (camelCase, null 명시, `releaseDate` ISO 8601 축약 그대로, `spotifyUrl` 추가, `moodTag` 제외).
  - `WTR-011` 개정: 채우는 필드에 `spotifyUrl` 추가.
  - `WTR-006` 개정: 캐시 키 `v1` ➔ `v2` (캐시 값 모양 변경).
  - `WTR-007` 개정: BFF 연동 후 서버 에러 코드 표시 규칙 추가.
  - 총 정책 수 60건 ➔ 61건 (`COM` 7건 ➔ 8건).
- **API 구현 반영**
  - `COM-008` 보완: 지원하지 않는 HTTP 메서드를 `NOT_FOUND`에 포함, 외부 장애 구분 기준을 도메인 에러 종류(`kind`)로 명시, 구현 근거와 검증 테스트 기입.
  - `WTR-005`, `WTR-006`, `WTR-011`: 컨트롤러·응답 DTO, 캐시 v2, `spotifyUrl` 매핑의 근거 코드와 검증 테스트 기입.

## 2026-10-16
- **BFF 서버 도입에 따른 정책 개정 및 ADR 신설** ([ADR-0001](../adr/ADR-0001-bff-and-redis-cache.md))
  - `WTR-005` 개정: 클라이언트 직접 병렬 호출(50곡) ➔ BFF 단일 엔드포인트(20곡 정제).
  - `WTR-006` 개정: 서버 Redis 30분 TTL 캐시 및 GPS 소수점 2자리 격자화 추가, 클라이언트 네트워크 캐시 폐기.
  - `COM-005` 신설: 외부 API 자격증명(Spotify Secret, OpenWeatherMap/Last.fm Key) 서버 은닉.
  - `COM-004`, `WTR-004` 비고 갱신, `OQ-WTR-004` 해소, `OQ-COM-001` 신규 등록.
  - 총 정책 수 55건 ➔ 56건 (`COM` 4건 ➔ 5건).
- **외부 API 연동(Phase 3) 정책 보강**
  - `WTR-003` 개정: 날씨 분류를 서버가 수행하도록 변경, 날씨 응답 필드(`condition`, `temperature`, `cityName`, `description`, `iconCode`) 명세, 분류 범위를 코드 기준(정확 범위)으로 정정 (동작 변경 없음).
  - `WTR-005` 개정: 날씨 요약 응답 필드를 `WTR-003` 정의로 명확화.
  - `WTR-006` 개정: 격자 좌표를 외부 API 호출에도 사용하도록 명시.
  - `COM-006` 신설: 외부 API 호출 타임아웃(연결 2초, 응답 3초) 및 재시도 없음 표준.
  - 총 정책 수 56건 ➔ 57건 (`COM` 5건 ➔ 6건).
- **Last.fm 연동(Phase 3-3) 정책 보강**
  - `WTR-010` 신설: Last.fm 수신 곡 정제 및 식별자 규칙 (결정적 id, 빈 값·중복 제거, 이미지는 Spotify 우선, 0곡이면 실패).
  - `COM-006` 개정: 실패 판정에 "HTTP 200 + 에러 본문" 추가.
  - `WTR-005` 개정: 곡 정제(WTR-010) 연결, 곡 이미지는 Spotify 우선.
  - `OQ-SRC-003` 비고 갱신: 날씨 추천 경로는 해소, 검색 경로는 미해결.
  - 총 정책 수 57건 ➔ 58건 (`WTR` 9건 ➔ 10건).

## 2026-10-15
- **초기 등록 (기존 코드베이스 scan 기반)**
  - 총 7개 영역(`COM`, `SRC`, `CHT`, `WTR`, `ARC`, `DIG`, `SET`), 55건 정책 초안/확정 등록.
  - 10개 핵심 검토 과제(`open-questions.md`) 도출.
  - 서비스 정책 단일 진실 공급원(SSOT) 체계 수립.
