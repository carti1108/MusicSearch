# 정책 변경 이력 (CHANGELOG)

모든 정책의 제정, 수정, 폐기 이력을 시간순으로 기록합니다.

---

## 2026-10-16
- **BFF 서버 도입에 따른 정책 개정 및 ADR 신설** ([ADR-0001](../adr/ADR-0001-bff-and-redis-cache.md))
  - `WTR-005` 개정: 클라이언트 직접 병렬 호출(50곡) ➔ BFF 단일 엔드포인트(20곡 정제).
  - `WTR-006` 개정: 서버 Redis 30분 TTL 캐시 및 GPS 소수점 2자리 격자화 추가, 클라이언트 네트워크 캐시 폐기.
  - `COM-005` 신설: 외부 API 자격증명(Spotify Secret, OpenWeatherMap/Last.fm Key) 서버 은닉.
  - `COM-004`, `WTR-004` 비고 갱신, `OQ-WTR-004` 해소, `OQ-COM-001` 신규 등록.
  - 총 정책 수 55건 ➔ 56건 (`COM` 4건 ➔ 5건).

## 2026-10-15
- **초기 등록 (기존 코드베이스 scan 기반)**
  - 총 7개 영역(`COM`, `SRC`, `CHT`, `WTR`, `ARC`, `DIG`, `SET`), 55건 정책 초안/확정 등록.
  - 10개 핵심 검토 과제(`open-questions.md`) 도출.
  - 서비스 정책 단일 진실 공급원(SSOT) 체계 수립.
