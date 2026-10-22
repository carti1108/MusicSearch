# [REC-001] 자체 음악 추천 알고리즘 및 무중단 폴백 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 음악 디깅(시드 곡 연쇄 탐색), 날씨 추천(상황별 큐레이션) | `Features/Digging`, `Features/Weather`, `Core/Recommendation` | 2026-10-22 |

---

## 1. 정책 개요
현재 글로벌 인기도 위주의 Last.fm API 의존성과 Spotify 추천 API 폐기에 대응하여, 사용자의 취향과 상황(날씨, 시간대, 감성)에 부합하는 정교한 세부 장르(Sub-genre) 및 무드(Mood) 기반의 **독자적인 콘텐츠 기반 추천 알고리즘 규칙**과 **로컬 서버 미구동 시의 투명한 무중단 Fallback 규격**을 정의합니다.

---

## 2. 추천 알고리즘 상세 규칙 (Algorithm Rules)

| 규격 ID | 규칙 항목 | 세부 로직 및 계산 공식 | 목적 및 기대 효과 |
| :--- | :--- | :--- | :--- |
| **[REC-001-A]** | **다차원 태그 유사도 우선** | 단순 대분류 장르가 아닌 세부 장르(Sub-genre) 및 분위기(Mood) 태그 벡터의 **코사인 유사도(Cosine Similarity)**를 기준으로 추천 후보군을 1차 정렬 | 장르 불일치 및 엉뚱한 곡 추천 방지 |
| **[REC-001-B]** | **신선도 보정 (Novelty Scoring)** | 최상위 인기곡들의 결과 독식을 방지하고 디깅의 묘미를 살리기 위해 정규화된 인기도에 감쇄 가중치($\lambda = 0.35$)를 적용하여 재랭킹:<br/>$$\text{FinalScore} = \text{CosineSim} \times (1 - \lambda \times \text{NormalizedPopularity})$$ | 항상 같은 차트곡만 추천되는 피로도 해소, 숨겨진 명곡 발굴 |
| **[REC-001-C]** | **날씨 문맥 매핑 (Prompt-to-Tags)** | 날씨 상태(비, 맑음, 눈 등), 기온, 시간대(새벽, 노을, 야간 등) 정보를 Gemini Flash Free API로 전달하여 3~5개의 정밀 무드/장르 태그 세트로 증폭하여 추천 쿼리로 주입 | 날씨 상황과 곡 분위기 간의 정밀한 감성 싱크 |

---

## 3. 예외 및 무중단 시스템 폴백 규칙 (Fallback Policy)

* **[REC-001-D] 무중단 클라이언트 투명 폴백**:
  1. iOS 클라이언트는 디깅 또는 날씨 추천 요청 시 로컬 추천 백엔드(`POST http://localhost:8000/api/recommend`)를 우선 호출합니다.
  2. 호출 타임아웃은 **최대 1.5초**로 제한합니다.
  3. 로컬 서버 프로세스가 실행 중이지 않거나(Connection Refused), 1.5초 타임아웃 초과 또는 5xx 오류 발생 시:
     - 사용자에게 일체의 에러 팝업, 경고창, 실패 토스트를 노출하지 않습니다.
     - 클라이언트는 즉시 **기존 Last.fm API 직접 호출로 투명하게 Fallback**하여 결과를 정상 렌더링합니다.
     - 사용자는 로컬 서버 구동 여부와 무관하게 끊김 없는 추천 서비스를 경험합니다.

---

## 4. 예외 및 연관 정책
- **시드 곡 메타데이터 부재**: 입력된 시드 곡이 로컬 메타데이터 DB에 존재하지 않을 경우, 시드 아티스트의 상위 무드 태그를 대신 추출하여 유사도를 계산합니다.
- **연관 정책 / 안건**:
  - [ARC-017: 자유 커스텀 태그 시스템](../ARC/ARC-017-custom-tagging-system.md) (유저 커스텀 태그를 추천 시드로 활용)
  - [ARC-018: 보관함 클라이언트-서버 동기화](../ARC/ARC-018-archive-client-server-sync.md) (보관함 데이터를 추천 엔진의 사용자 선호 벡터로 연동)
  - [WTR-004: 날씨-무드 태그 매핑](../WTR/WTR-004-weather-to-mood-tag-random-mapping.md) (Gemini AI 무드 생성으로 고도화)
  - [ADR-0003: 자체 추천 엔진 및 로컬 백엔드/Gemini 채택](../../adr/ADR-0003-custom-recommendation-engine.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- Backend (FastAPI): `MusicSearch-Recommend/app/services/recommend_service.py` (코사인 유사도 & 신선도 계산)
- Backend (FastAPI): `MusicSearch-Recommend/app/services/gemini_service.py` (날씨/문맥 무드 증폭)
- Backend (FastAPI): `MusicSearch-Recommend/app/db/sqlite.py` (음원 메타데이터 SQLite DB)
- iOS: `MusicSearch/Features/MusicDigging/Shared/Data/Sources/DiggingRepositoryImpl.swift` (1.5s 타임아웃 & Last.fm 무중단 Fallback)
- iOS: `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherRecommendationRepositoryImpl.swift`

### 추천 파이프라인 흐름도
```mermaid
flowchart LR
    A[입력: 시드 곡 / 날씨] --> B{AI 무드 확장 필요?}
    B -- 날씨/복합문맥 --> C[Gemini Flash Free API<br/>무드 태그 생성]
    B -- 시드 곡 --> D[트랙 태그 벡터 추출]
    C --> E[SQLite 로컬 메타데이터 DB]
    D --> E
    E --> F[코사인 유사도 계산]
    F --> G[인기도 감쇄 재랭킹]
    G --> H[최종 추천 목록 반환]
```

### 무중단 클라이언트 폴백 시퀀스
```mermaid
sequenceDiagram
    autonumber
    actor User as 사용자
    participant iOS as iOS 앱 (MusicSearch)
    participant Back as 로컬 추천 서버 (FastAPI)
    participant LFM as Last.fm API

    User->>iOS: 음악 디깅 / 날씨 추천 요청
    iOS->>Back: POST /api/recommend (Timeout: 1.5s)
    alt 로컬 서버 정상 응답
        Back-->>iOS: REC-001 기반 정밀 추천 목록 반환
        iOS-->>User: 신선한 추천 결과 렌더링
    else 로컬 서버 미구동 또는 타임아웃 (1.5s)
        Back--xiOS: 연결 실패 / 타임아웃
        iOS->>LFM: [Fallback] Last.fm API 직접 호출
        LFM-->>iOS: 기존 추천 목록 반환
        iOS-->>User: Fallback 결과 렌더링 (중단/에러 없음)
    end
```
</details>
