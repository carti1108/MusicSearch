# ⚙️ SET (Settings - 설정) 정책 가이드

MusicSearch의 Spotify 계정 OAuth 연동 및 연동 해제, 토큰 관리 정책입니다.

---

## 1. 설정 및 계정 연동 흐름

```mermaid
flowchart TD
    A[설정 화면 진입] --> B{Spotify 연동 상태?<br/>SET-001}
    B -- 미연동 --> C['Spotify 계정 연동' 셀 노출]
    C --> D[탭 시 Spotify OAuth 로그인 웹뷰 오픈]
    B -- 연동 완료 --> E[프로필 이미지, 닉네임, 'Connected' 녹색 뱃지 노출]
    E --> F['연동 해제' 버튼 탭]
    F --> G[확인 팝업 없이 즉시 토큰 파기 & 미연동 복귀]
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **SET-001** | Spotify 계정 연동/해제 | OAuth 웹뷰 연동, 성공 시 프로필/녹색뱃지 표시, 해제 시 확인 팝업 없이 즉시 토큰 파기 | 'Connected' 녹색 뱃지 | [상세보기](./SET-001-spotify-account-connection.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-SET-001] 설정 화면 일반 설정 항목 부재** ([SET-001](./SET-001-spotify-account-connection.md) 관련): 현재 Spotify 연동만 존재하므로 캐시 삭제, 앱 버전 표시, 오픈소스 라이선스 등 일반 설정 메뉴 확충 검토 필요.
