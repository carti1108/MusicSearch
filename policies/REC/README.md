# 🧠 REC (Recommendation - 추천 엔진) 정책 가이드

MusicSearch의 음악 디깅(시드 곡 기반 탐색) 및 날씨 추천 시 활용되는 **독자 콘텐츠 기반 추천 알고리즘(코사인 유사도 및 Novelty 감쇄), Gemini AI 기반 무드 증폭, 로컬 서버 미구동 시의 무중단 Fallback** 정책입니다.

---

## 1. 추천 데이터 및 처리 흐름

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

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 시스템 동작 / 장애 폴백 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **REC-001** | 자체 추천 엔진 및 폴백 | 세부 장르/무드 벡터 코사인 유사도, 인기도 감쇄($\lambda=0.35$), Gemini 프롬프트 확장 | 1.5초 타임아웃 또는 서버 미구동 시 Last.fm 투명 폴백 | [상세보기](./REC-001-recommendation-engine.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ⚠️ **[OQ-REC-001] 로컬 메타데이터 DB 용량 최적화**: 3~5만 곡 규모의 SQLite DB 초기 번들링 또는 최초 실행 시 다운로드 방식 협의 필요.
* ⚠️ **[OQ-REC-002] Gemini API Quota 초과 시 대응**: 분당 요청 한도(RPM) 초과 시 기본 날씨 정적 매핑([WTR-004](../WTR/WTR-004-weather-to-mood-tag-random-mapping.md))으로의 자동 전환 규격 확정 필요.
