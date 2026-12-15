# ⚙️ SET (Settings - 설정) 정책 가이드

MusicSearch의 곡을 열 음악 앱 선택과 Spotify 계정 OAuth 연동 및 연동 해제, 토큰 관리 정책입니다.

---

## 1. 설정 및 계정 연동 흐름

```mermaid
flowchart TD
    A[설정 탭 진입] --> L[내 체크리스트<br/>ARC-022]
    A --> B{Spotify 연동 상태?<br/>SET-001}
    B -- 미연동 --> C['Spotify 연결' 버튼 노출]
    C --> D[탭 시 Spotify OAuth 로그인 웹뷰 오픈]
    B -- 연동 완료 --> E[닉네임과 '연결됨' 노출<br/>닉네임 조회 실패 시 '연결됨'만]
    E --> F['연결 해제' 버튼 탭]
    F --> G[확인 팝업 없이 즉시 토큰 파기 & 미연동 복귀]
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **SET-001** | Spotify 계정 연동/해제 | 설정 탭(세 번째 탭), OAuth 웹뷰 연동, 성공 시 닉네임·'연결됨' 표시, 해제 시 확인 팝업 없이 즉시 토큰 파기 | 닉네임 조회 실패 시 '연결됨'만 | [상세보기](./SET-001-spotify-account-connection.md) |
| **SET-002** | 곡을 열 음악 앱 선택 | Spotify·Apple Music 중 선택(기본 Spotify), 기기에만 저장, 요청마다 `app`, 로그인 불필요 | 고른 앱의 곡 화면, 없으면 검색 화면 | [상세보기](./SET-002-music-app-selection.md) |
| **ARC-022** | 내 체크리스트 관리 | 설정 탭 → 내 체크리스트에서 체크 항목 추가·이름 바꾸기·순서·삭제 (규칙 소유: ARC) | 삭제 시 확인 창 | [상세보기](../ARC/ARC-022-my-checklist.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-SET-001] 설정 화면 일반 설정 항목 부재** ([SET-001](./SET-001-spotify-account-connection.md) 관련): 현재 Spotify 연동만 존재하므로 캐시 삭제, 앱 버전 표시, 오픈소스 라이선스 등 일반 설정 메뉴 확충 검토 필요.
