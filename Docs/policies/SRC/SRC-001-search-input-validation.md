# [SRC-001] 검색어 입력 검증 및 공백 처리

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 검색 화면 (`TrackSearch`) | `Features/TrackSearch` | 2026-10-15 |

---

## 1. 정책 개요
사용자가 검색어를 입력할 때 앞뒤 공백 및 불필요한 개행을 자동 정규화하며, **빈 문자열 입력 시 즉각적인 상태 초기화**를 수행합니다.

---

## 2. 상세 규칙 및 기준
| 검증 단계 | 처리 규칙 | 비고 |
| :--- | :--- | :--- |
| **문자열 정규화** | 입력 텍스트의 앞뒤 공백 및 개행 제거 (`trimmingCharacters`) | 단어 사이의 공백은 유지 |
| **빈 문자열 판정** | 정규화 결과가 빈 문자열(`""`)인 경우 | 공백만 입력된 경우도 빈 문자열로 간주 |
| **초기화 동작** | 진행 중인 비동기 검색 Task 즉시 취소, 결과 목록 비우기, 오프셋(0) 및 카운트(0) 리셋, 로딩 뷰 숨김 | 즉시 검색 대기(초기) 화면으로 전환 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 검색창에서 텍스트를 모두 지우거나 공백만 남길 경우, 대기 중이던 검색 요청이 취소되고 검색 결과가 화면에서 즉시 사라집니다.
- 별도의 안내 알럿 없이 자연스럽게 초기 대기 화면으로 복귀합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [SRC-002: 검색어 디바운스 및 중복 방지](./SRC-002-search-input-debounce.md)
- [SRC-009: 검색 화면 사용자 안내 문구](./SRC-009-search-ui-texts-and-errors.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:92-109; MusicSearch/Features/TrackSearch/Shared/Domain/Sources/SearchTracksUseCaseImpl.swift:40-43`

### 주요 값 및 원문 표현식
- ``keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true``

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
