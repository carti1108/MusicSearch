# [ARC-010] 보관함 내 검색 및 외부 음원 메타데이터 검색 디바운스

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 검색 (`ArchiveSearchFeature`, `ArchiveTrackSearchFeature`) | `Features/Archive/ArchiveSearch` | 2026-10-15 |

---

## 1. 정책 개요
보관함 내부 트랙을 검색할 때와, 신규 등록 시 외부 Spotify 음원을 검색할 때의 **디바운스(Debounce) 시간 및 검색 결과 수량 제한**을 규정합니다.

---

## 2. 상세 규칙 및 기준
| 검색 유형 | 대상 데이터 | 디바운스 시간 | 검색 조건 및 페이징 제한 |
| :--- | :--- | :---: | :--- |
| **보관함 로컬 검색** | SwiftData 저장 트랙 | **300ms** | 곡명, 아티스트, 장르명 부분 일치 검색 |
| **외부 음원 검색** | Spotify Web API 음원 | **500ms** | 1회 최대 **20건 제한** (`offset: 0`) |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 검색창에 글자를 입력하는 동안에는 요청이 대기하며, 입력이 멈춘 후 지정된 디바운스 시간이 경과하면 검색이 실행됩니다.
- 검색 결과가 0건일 경우 화면 중앙에 안내 문구가 노출됩니다:
  > **안내 문구**: `검색 결과가 없습니다.`

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [SRC-002: 검색 디바운스 공통 정책](../SRC/SRC-002-search-input-debounce.md)
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveSearch/Sources/TCA/ArchiveSearchFeature.swift:59-70; MusicSearch/Features/Archive/ArchiveTrackSearch/Sources/TCA/ArchiveTrackSearchFeature.swift:69-80`

### 주요 값 및 원문 표현식
- `로컬 검색 디바운스 300ms, 외부 검색 디바운스 500ms (1회 20건 제한, offset 0)`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-ARC-005 관련 (최근 검색어 추가 누락 버그)`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
