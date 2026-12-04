# 🎵 DIG (MusicDigging - 음악 디깅) 정책 가이드

MusicSearch의 핵심 사용자 경험인 씨앗 트랙(Seed Track) 기반 연쇄 유사 음악 탐색 및 추천 캐러셀 정책입니다.

---

## 1. 음악 디깅 핵심 흐름

```mermaid
flowchart LR
    A[씨앗 트랙 주입<br/>SRC-012] --> B[상단 Seed Track 헤더 표시]
    B --> C[연관 유사 음악 비동기 탐색<br/>백엔드 /curation/similar REC-001]
    C --> D[추천 트랙 캐러셀 렌더링]
    D --> E[추천 곡 탭!] --> F[새로운 Seed Track으로 즉시 교체<br/>DIG-001]
    F --> C
```

---

## 2. 정책 한눈에 보기 (Policy Matrix)

| 정책 ID | 정책명 | 핵심 규칙 및 제약 기준 | 사용자 안내 / 시스템 동작 | 상세 링크 |
| :---: | :--- | :--- | :--- | :---: |
| **DIG-001** | 시드 기반 연쇄 디깅 | 추천 곡 탭 시 상단 기준 곡 교체, 이전 태스크 즉시 취소 후 백엔드 `GET /api/v1/curation/similar`로 재조회 (iOS 전환은 #7) | 무한 연쇄 음악 탐색 경험 제공 | [상세보기](./DIG-001-seed-based-recursive-digging.md) |
| **DIG-002** | 디깅 UI 문구 규정 | 헤더 타이틀 'Digging', 추천 로드 실패 시 시스템 에러 알럿 문구 표준화 | '추천 곡을 불러오지 못했습니다.' | [상세보기](./DIG-002-digging-ui-texts-and-errors.md) |
