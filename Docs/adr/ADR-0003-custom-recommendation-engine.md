# [ADR-0003] 자체 콘텐츠 기반 추천 엔진 및 로컬 백엔드/Gemini AI 채택

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `대체됨 (→ [ADR-0010](./ADR-0010-in-backend-metadata-recommendation-engine.md))` | 2026-10-22 | 로컬 백엔드(Python FastAPI), `MusicSearch` (iOS) | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [ARC-017](../policies/ARC/ARC-017-custom-tagging-system.md), [ARC-018](../policies/ARC/ARC-018-archive-client-server-sync.md), [WTR-004](../policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md) |

---

## 1. 배경
현재 `MusicSearch`의 음악 탐색 기능(씨앗 곡 기반 디깅, 날씨 기반 추천)은 Last.fm API에 전적으로 의존하고 있어 다음과 같은 한계가 존재했습니다:
1. **추천의 단조로움**: 글로벌 인기도 기반 정적 랭킹으로 인해 항상 같은 대표 인기곡만 반복 추천되는 문제 발생.
2. **외부 API 제약**: Spotify의 세부 오디오 특성(BPM, 댄서빌리티 등) 기반 추천 API(`/v1/recommendations`)가 폐기되어 대안 필요.
3. **인프라 비용 제약**: 개인 포트폴리오 프로젝트로서 클라우드 AI/추천 서버 운영 비용을 **0원으로 유지**해야 함.

본 결정은 세부 장르와 무드를 정교하게 반영하는 **독자적인 추천 알고리즘**을 수립하고, **로컬 백엔드 및 Gemini AI 아키텍처**를 채택하기 위해 결정되었습니다.

---

## 2. 결정

1. **Python(FastAPI) 기반 경량 로컬 추천 서버 운영**:
   - iOS 시뮬레이터 및 로컬 개발 환경에서 `localhost:8000`으로 통신하는 경량 비동기 마이크로서비스를 운영합니다.
2. **로컬 SQLite 메타데이터 DB 구축**:
   - 3~5만 곡 규모의 오픈소스 음원 메타데이터(세부 장르, 무드 태그, 정규화된 인기도)를 로컬 SQLite로 경량화하여 탑재합니다.
3. **수학적 추천 알고리즘 구현**:
   - **다차원 태그 벡터화**: 아티스트 및 트랙의 세부 장르/무드 태그를 벡터화하여 코사인 유사도(Cosine Similarity)를 계산합니다.
   - **인기도 감쇄(Novelty Scoring)**: 뻔한 최상위 인기곡 독식을 배제하고 숨은 명곡을 발굴하기 위해 감쇄 가중치를 적용합니다:
     $$\text{FinalScore} = \text{CosineSim} \times (1 - \lambda \times \text{NormalizedPopularity})$$
4. **Gemini Flash AI 감성 확장 (Prompt-to-Tags)**:
   - Google의 무료 Gemini Flash API를 연동하여 날씨(기온, 날씨 상태) 및 시간대 문맥을 정밀한 음악 무드/세부장르 태그 세트(3~5개)로 증폭합니다.
5. **무중단 클라이언트 투명 Fallback 보장**:
   - iOS 클라이언트는 1.5초 타임아웃을 두고 로컬 서버를 호출하되, 서버 프로세스 미실행(Connection Refused) 또는 오류 발생 시 에러 알럿 없이 **기존 Last.fm API로 즉시 투명하게 Fallback**합니다.

---

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **클라우드 머신러닝 서버 (AWS SageMaker 등)** | 고성능 모델 구동, 상시 가동 | 매달 수십만 원의 고정 인프라 비용 발생 (비용 0원 원칙 위배) |
| **순수 Last.fm 유사곡 API 유지** | 추가 개발 비용 없음 | 뻔한 메이저 곡만 맴돌며 세부 무드/장르 반영 불가 |
| **iOS 온디바이스 CoreML 추론** | 서버 불필요 | 수만 곡 임베딩 벡터 및 메타데이터 DB로 인한 앱 번들 크기(수백 MB) 폭증 |
| **로컬 FastAPI + SQLite + Gemini Flash (채택)** | 인프라 비용 0원, 0.05초 초고속 유사도 계산, 차별화된 알고리즘 설계 역량 입증 | 로컬 서버 미실행 시를 대비한 Last.fm 무중단 Fallback 처리 필수 |

---

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 0원의 인프라 비용, 외부 API 호출 지연 없는 고속 추천(0.05s 이내), 참신한 음악 디깅 경험, Gemini AI 문맥 처리 역량 확보 |
| **감수하는 것** | 로컬 개발 환경에서 FastAPI 서버 프로세스를 별도 기동해야 하는 번거로움 (무중단 Fallback으로 완화) |
| **감수하는 것** | 초기 음원 메타데이터 데이터셋 정제 및 SQLite 색인 구축 작업 필요 |

---

## 5. 아키텍처 다이어그램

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
