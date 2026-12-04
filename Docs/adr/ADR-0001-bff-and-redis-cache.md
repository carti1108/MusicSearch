# [ADR-0001] BFF 서버 및 Redis 캐시 계층 채택

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `대체됨 (→ ADR-0017, 캐시 부분)` | 2026-10-16 | `MusicSearch-Back`, `MusicSearch` (iOS) | [WTR-005](../policies/WTR/WTR-005-track-fetch-and-metadata-enrichment.md), [WTR-006](../policies/WTR/WTR-006-cache-policy-and-no-auto-refresh.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md) |

---

## 1. 배경
iOS 클라이언트가 날씨 추천을 위해 외부 API를 직접 호출하면서 다음 문제가 발생했습니다.

| 문제 | 내용 |
| :--- | :--- |
| **자격증명 노출** | Spotify Client Secret 등이 앱 번들에 포함되어 바이너리 분석으로 추출될 수 있음 |
| **네트워크 왕복(RTT) 부하** | 날씨 조회 ➔ Last.fm 50곡 조회 ➔ Spotify 50곡 보강(8개 병렬)을 앱이 순차적으로 수행 |
| **외부 API Rate Limit** | 사용자가 늘수록 같은 지역의 같은 요청이 외부 API로 중복 전달됨 |

---

## 2. 결정
1. **Kotlin / Spring Boot 기반 BFF(Backend For Frontend) 서버**를 두고, 클라이언트는 `GET /api/v1/curation/weather?lat=&lon=` **단일 엔드포인트만 호출**한다.
2. BFF 내부에서 `날씨 조회 ➔ 무드 매핑 ➔ Last.fm 20곡 ➔ Spotify 보강`을 집계(API Aggregation)한다.
3. 결과를 **위경도 소수점 2자리 격자 키로 Redis에 TTL 30분간 캐싱**한다.
4. 모든 외부 API 자격증명은 서버 환경변수로만 보관한다.

---

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **앱 직접 호출 유지** | 서버 운영 부담 없음 | 비밀키 노출을 막을 수 없고 호출 횟수·캐시 공유가 불가능 |
| **Serverless (AWS Lambda 등)** | 서버 관리 불필요, 사용량 과금 | 콜드 스타트 지연, 클라우드 계정·과금 필요 (**100% 무료 로컬 완결** 원칙과 불일치) |
| **RDB(PostgreSQL)에 캐시 저장** | 영구 저장, 쿼리 유연성 | 디스크 기반이라 느리고, 만료(TTL)를 직접 구현해야 함. 추천 결과는 영구 보관 대상이 아님 |
| **서버 인메모리 캐시 (Caffeine 등)** | 가장 단순하고 빠름 | 서버 재시작 시 소실, 서버를 여러 대로 늘리면 캐시 공유 불가 |
| **Redis (채택)** | 메모리 기반 고속(~10ms), TTL 내장, 서버 간 공유 가능 | 별도 프로세스 운영 필요 (Docker Compose로 로컬 해결) |

---

## 4. 트레이드오프
| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 시크릿 은닉, 클라이언트 호출 1회로 단축, 외부 API 호출량 감소, 응답 속도 향상(캐시 Hit 시 ~10ms) |
| **감수하는 것** | 운영할 서버(장애 지점)와 Redis가 추가됨 |
| **감수하는 것** | 30분 동안 같은 격자는 같은 곡이 반환됨 (당겨서 새로고침해도 동일, 실제 날씨 변화도 지연 반영) |
| **감수하는 것** | 같은 격자에 동시 요청이 몰리면 Cache Miss가 겹쳐 외부 API가 중복 호출될 수 있음 (캐시 스탬피드) |
| **감수하는 것** | Redis 장애 시 캐시 없이 응답(fail-open)하므로 그동안 외부 API 호출이 늘어남 ([WTR-006](../policies/WTR/WTR-006-cache-policy-and-no-auto-refresh.md)) |

---

## 5. 알려진 한계 및 향후 과제
- **새로고침 우회**: 당겨서 새로고침 시 캐시를 무시하는 `refresh=true` 파라미터 도입 여부 (Rate Limit 위험과 비교 검토)
- **캐시 스탬피드 완화**: 동일 키 동시 요청을 1회로 합치는 방식 검토
- **2단계 캐싱**: 날씨 조회 결과를 추천 결과와 분리하여 더 짧은 TTL로 캐싱하는 방안
- **외부 API 장애 대응**: 타임아웃, 재시도, 폴백 정책 정립 ([OQ-WTR-005](../policies/open-questions.md) 연계)
- **미이관 경로**: 트랙 검색(SRC)·차트(CHT)·디깅(DIG) 경로의 BFF 이관 및 클라이언트 잔존 자격증명(Last.fm, Spotify) 정리 ([OQ-COM-001](../policies/open-questions.md))
- **영구 저장소 도입 시점**: 사용자·즐겨찾기 등 영구 데이터가 필요해지는 시점에 PostgreSQL을 추가 (현재 범위에서는 불필요)
- **추천 소스 교체 대비 구조**: 외부 API에 묶이지 않도록 포트-어댑터 구조와 멀티모듈을 채택 ([ADR-0002](./ADR-0002-ports-and-adapters-multi-module.md))

---

<details>
<summary><b>🛠️ 구현 참고 (클릭하여 펼치기)</b></summary>

### 캐시 키 및 값
- `키: curation:weather:{lat}:{lon}` (소수점 2자리 `HALF_UP`)
- `값: 날씨 요약 + 20곡 JSON, TTL 30분`

### 로컬 인프라
- `Docker Compose: Redis 7 (이번 범위 필수), PostgreSQL 16 / MinIO (이번 범위 미사용 시 제외 가능)`

### 변경 이력
- `2026-10-16 최초 작성 및 승인`
</details>
