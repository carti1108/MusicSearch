# 🧠 REC (Recommendation - 추천 엔진) 정책 가이드

MusicSearch의 음악 디깅(시드 곡 기반 탐색) 및 날씨 추천 시 활용되는 **백엔드 내장 추천 엔진(곡 메타데이터 기반 장르·무드 코사인 유사도, Novelty 감쇄, 다양성 선택)과 카탈로그 수집** 정책입니다. Last.fm은 쓰지 않습니다.

---

## 1. 추천 데이터 및 처리 흐름

```mermaid
flowchart LR
    W[날씨 + 시각] --> WM[무드 규칙 표]
    S[시드 곡] --> SR[시드 해석<br/>카탈로그 → 직접 지정 → MusicBrainz 곡 장르]
    C[(카탈로그<br/>Apple 차트·iTunes<br/>장르: 직접 지정 → MusicBrainz 곡 → Apple<br/>주 1회 수집)] --> SIM
    WM --> SIM[장르·무드 코사인 유사도]
    SR --> SIM
    SIM --> G[인기도 감쇄 재랭킹]
    G --> H[상위 100곡 가중 무작위<br/>아티스트당 2곡 · 20곡]
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 시스템 동작 / 장애 폴백 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **REC-001** | 자체 추천 엔진 (백엔드 내장) | 장르 2단 분류·무드 벡터 코사인 유사도, 인기도 감쇄($\lambda=0.35$), 날씨 무드 규칙 표, 상위 100곡 가중 무작위·아티스트당 2곡, 곡 장르는 직접 지정 → MusicBrainz → Apple(아티스트 장르 안 씀) | 카탈로그 비어 있음·0곡은 `TRACKS_UNAVAILABLE`, 폴백 없음 (#14 전환 후 적용) | [상세보기](./REC-001-recommendation-engine.md) |

---

## 3. 검토 중인 안건 (Open Questions)
* ✅ **[OQ-REC-001] 로컬 메타데이터 DB 용량 최적화 — 해소됨 (2026-10-25)**: 카탈로그는 앱에 번들하지 않고 서버가 사용자 데이터 폴더의 SQLite 파일로 직접 수집·보관.
* ✅ **[OQ-REC-002] Gemini API Quota 초과 시 대응 — 해당 없음 (2026-10-25)**: 날씨 무드는 규칙 표([WTR-004](../WTR/WTR-004-weather-to-mood-tag-random-mapping.md))로 결정하고 Gemini를 기본값으로 쓰지 않음.
