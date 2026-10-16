# [WTR-005] 추천 트랙 수신 및 메타데이터 보강

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 날씨 추천 트랙 보강 (`TrackRepositoryImpl`, `EnrichTracksUseCaseImpl`) | `Features/TrackSearch/Shared/Domain` | 2026-10-15 |

---

## 1. 정책 개요
선택된 무드 태그로 Last.fm에서 **상위 50곡을 수신한 후, 전량에 대해 최대 8개 병렬로 Spotify 검색을 호출하여 앨범 커버를 보강**하는 정책입니다.

---

## 2. 상세 규칙 및 기준
| 파이프라인 단계 | 호출 서비스 및 파라미터 | 규격 및 제약 |
| :--- | :--- | :--- |
| **1단계: 태그 트랙 조회** | Last.fm `tag.gettoptracks` | **기본 50곡** 조회 (`limit: 50`) |
| **2단계: 메타데이터 보강** | Spotify Web API 검색 | **50곡 전량 대상**, **최대 8개 동시 병렬** (`maxConcurrent: 8`) |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자가 화면을 열면 50곡 전체에 대한 메타데이터 보강이 백그라운드에서 진행되며 캐러셀에 순서대로 반영됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: Spotify 검색 실패 시 Last.fm 원본 정보 유지
- **연관 정책 / 안건**:
- [OQ-WTR-004: 50곡 전량 보강 부하 검토](../open-questions.md#oq-wtr-004-lastfm-50곡-전량에-대해-spotify-8개-병렬-호출-부하-wtr-005)
- [SRC-006: 메타데이터 보강 동시성](../SRC/SRC-006-metadata-enrichment-concurrency.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Shared/Data/Sources/TrackRepositoryImpl.swift:36-42; MusicSearch/Features/TrackSearch/Shared/Domain/Sources/EnrichTracksUseCaseImpl.swift:24-65`

### 주요 값 및 원문 표현식
- `Last.fm 조회 기본 50곡, 메타데이터 보강 최대 동시 요청 수 8개`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-WTR-004 관련 (캐러셀에서 소비되는 상위 10~20곡만 슬라이싱 보강하는 최적화 검토 중)`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
