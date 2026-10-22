# ⚙️ COM (Common - 전역 공통) 정책 가이드

MusicSearch 앱 전역에서 공통으로 사용되는 비동기 이미지 로딩/재시도, 에러 프레젠테이션, 로딩 인디케이터, 전역 30초 오디오 미리듣기(Peek & Play), Spotify 인프라 및 **BFF 서버의 외부 API 자격증명 은닉, 호출 타임아웃/재시도 표준, 서버 Spotify 토큰 관리, API 에러 응답 규격** 정책입니다.

---

## 1. 전역 공통 처리 흐름

```mermaid
flowchart TD
    subgraph UI프레젠테이션["1. 전역 UI 프레젠테이션 표준"]
        A[비동기 작업 시작] --> B[로딩 인디케이터 표시<br/>UIActivityIndicatorView .medium 화이트 COM-003]
        B --> C{결과 상태?}
        C -- 성공 --> D[로딩 인디케이터 자동 숨김]
        C -- 에러 발생 --> E[ErrorPresentable 공통 알럿 노출<br/>연속 중복 방지 COM-002]
        E --> F[재시도 핸들러 분기: 확인 or 재시도/취소]
    end

    subgraph 이미지및인프라["2. 원격 이미지 & Spotify 인프라"]
        G[원격 이미지 로딩] --> H[다운샘플링 & 백그라운드 디코딩<br/>COM-001]
        H --> I{로딩 실패?}
        I -- Yes --> J[1초 간격 최대 3회 자동 재시도]
        K[Spotify API 호출] --> L{토큰 만료?}
        L -- Yes --> M[Client Credentials 자동 재발급 & 웹 폴백<br/>COM-004]
    end

    subgraph 자격증명은닉["3. 외부 API 자격증명 은닉 & 호출 표준"]
        N[iOS 앱] -->|위경도만 전달| O[BFF 서버]
        O --> P[환경변수에서 Key/Secret 조회<br/>COM-005]
        P --> Q[OpenWeatherMap / Last.fm / Spotify 호출]
        Q --> R[연결 2초 · 응답 3초 타임아웃, 재시도 없음<br/>COM-006]
        Q --> S[Spotify 토큰 메모리 보관 · 만료 60초 전 갱신<br/>401 시 1회 재발급 COM-007]
        O --> T[실패 시 code · message 본문<br/>400 · 404 · 502 · 500 COM-008]
    end
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 시스템 동작 / UI 규격 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **COM-001** | 이미지 로딩 및 재시도 | 맞춤 다운샘플링(300x300pt), 백그라운드 디코딩, 최대 3회 1초 간격 재시도 | 0.2초 페이드인 전환 애니메이션 | [상세보기](./COM-001-remote-image-loading-retry.md) |
| **COM-002** | 전역 에러 알럿 표준 | ErrorPresentable 프로토콜 채택, 동일 메시지 연속 중복 차단 | 타이틀 '오류', [확인] 또는 [재시도/취소] | [상세보기](./COM-002-global-error-presentation-standard.md) |
| **COM-003** | 전역 로딩 인디케이터 | LoadingPresentable 표준 ActivityIndicator, .medium 크기, 화이트 | 정지 시 자동 숨김 (`hidesWhenStopped`) | [상세보기](./COM-003-global-loading-indicator-standard.md) |
| **COM-004** | Spotify 토큰/웹폴백 | 만료 시 Client Credentials 자동 갱신 재시도, 실패 시 웹 검색 URL 폴백 | 끊김 없는 Spotify 연동 유지 | [상세보기](./COM-004-spotify-token-refresh-and-fallback.md) |
| **COM-005** | 외부 API 자격증명 서버 은닉 | Spotify Secret, OpenWeatherMap/Last.fm Key를 서버 환경변수로만 보관, 앱·응답·로그·Git 포함 금지 | 앱은 위경도만 전달, 키 교체 시 앱 재배포 불필요 | [상세보기](./COM-005-external-api-credential-hiding.md) |
| **COM-006** | 외부 API 타임아웃/재시도 | 연결 2초, 응답 대기 3초, 재시도 없음, 실패 시 WTR-007에 따라 표준 에러 응답 | 장애 시 최대 약 5초 안에 에러 안내 | [상세보기](./COM-006-external-api-timeout-and-retry.md) |
| **COM-007** | 서버 Spotify 토큰 관리 | Client Credentials 토큰을 메모리에 보관, 만료 60초 전 갱신, 동시 갱신은 1회로 묶음, 401이면 1회 재발급 후 재시도 | 사용자는 토큰을 의식하지 않음 | [상세보기](./COM-007-server-spotify-token-management.md) |
| **COM-008** | BFF API 에러 응답 규격 | 본문 `{code, message}`, 400 잘못된 요청·좌표, 404 없는 경로, 502 날씨·곡 외부 장애, 500 그 외. 내부 정보는 로그에만 | 앱은 `code`로 분기, 문구는 서버 기본값을 덮어쓸 수 있음 | [상세보기](./COM-008-bff-api-error-response.md) |
| **COM-009** | 전역 음악 미리듣기 (Peek & Play) | iTunes Search API 30초 음원 연동, 롱프레스(≥0.25s) 재생/손 떼면 정지, 단일 재생 배타성 | 학습 툴팁, 미지원 시 Shake+토스트 | [상세보기](./COM-009-global-audio-preview.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-COM-001] 클라이언트 잔존 자격증명** ([COM-005](./COM-005-external-api-credential-hiding.md) 관련): 트랙 검색(SRC)·차트(CHT)·디깅(DIG) 등 BFF 미이관 경로에서 iOS가 Last.fm과 Spotify를 직접 호출하므로 두 서비스의 자격증명이 클라이언트에 남아있음. (날씨 키는 iOS 연동 후 제거 가능) 이관 범위와 시점 결정 필요.
