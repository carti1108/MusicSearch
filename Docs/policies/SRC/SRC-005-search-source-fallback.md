# [SRC-005] 검색 소스 폴백 (Spotify → Last.fm)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 트랙 검색 UseCase (`SearchTracksUseCaseImpl`) | `Features/TrackSearch/Shared/Domain` | 2026-12-04 |

---

## 1. 정책 개요
외부 음원 API의 장애나 검색 공백에 대비하여, **1차 Spotify 검색 실패 또는 0건 시 2차 Last.fm 검색으로 자동 폴백(Fallback)**합니다.

---

## 2. 상세 규칙 및 기준
| 우선순위 | 대상 음원 소스 | 호출 조건 | 동작 상세 |
| :---: | :--- | :--- | :--- |
| **1차 (Primary)** | **Spotify Web API** | 기본 최초 호출 | 글로벌 음원 카탈로그 기준 20건 조회 |
| **2차 (Fallback)** | **Last.fm API** | **Spotify 호출 에러** 또는 **결과 0건** | Last.fm 트랙 검색으로 대체 조회 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자에게는 소스 전환 과정이 노출되지 않고 매끄럽게 통합된 검색 결과가 표시됩니다.
- 두 소스가 모두 실패하거나 0건인 경우에만 '검색 결과가 없습니다' 화면이 나타납니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 두 소스 모두 실패 시 최종 빈 결과 반환
- **연관 정책 / 안건**:
- [OQ-SRC-002: 결과 0건 시 Last.fm 폴백 의도 검토](../open-questions.md#oq-src-002-검색-결과-0건-시-lastfm-폴백-의도-src-005)
- [SRC-006: 메타데이터 보강 동시성](./SRC-006-metadata-enrichment-concurrency.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Shared/Domain/Sources/SearchTracksUseCaseImpl.swift:45-63`

### 주요 값 및 원문 표현식
- `1차 MusicAppService(Spotify) -> 실패 또는 결과 0건 시 2차 TrackRepository(Last.fm)`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-SRC-002 관련 (Spotify 정상 응답 0건일 때도 Last.fm 폴백할지 여부 협의 중)`

### 변경 이력
- `2026-12-04 폐기: 외부 검색을 iTunes Search 단일 출처로 전환하고 Last.fm 제거 (ADR-0018)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
