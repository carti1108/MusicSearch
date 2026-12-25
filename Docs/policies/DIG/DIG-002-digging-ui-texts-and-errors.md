# [DIG-002] 디깅 화면 안내 및 에러 문구 규정

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 디깅 뷰 및 인터랙터 (`MusicDiggingViewController`, `MusicDiggingInteractor`) | `Features/MusicDigging/Feature` | 2026-12-25 |

---

## 1. 정책 개요
> **폐기 (2026-12-25)**: 이 문구를 쓰던 `MusicDigging` 화면은 2026-12-12에 iOS 코드에서 지웠다. 새 디깅 화면([DIG-003](./DIG-003-clue-digging-flow.md))의 문구는 [OQ-DIG-007](../open-questions.md)에서 정한다. 아래 내용은 기록으로 남긴다.

음악 디깅 화면의 네비게이션 헤더 타이틀과 유사 음원 추천 로드 실패 시 노출되는 표준 에러 문구를 정의합니다.

---

## 2. 상세 규칙 및 기준
| 노출 위치 | 표준 문구 | 형태 |
| :--- | :--- | :--- |
| **상단 타이틀** | `Digging` | 네비게이션 헤더 |
| **추천 로드 실패 알럿** | `추천 곡을 불러오지 못했습니다.` | 시스템 에러 팝업 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 네트워크 에러 등으로 연관 곡을 가져오지 못했을 때 시스템 알럿이 표시됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [COM-002: 전역 에러 알럿 표준](../COM/COM-002-global-error-presentation-standard.md)
- [DIG-001: 연쇄 유사 음악 탐색](./DIG-001-seed-based-recursive-digging.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/MusicDigging/Feature/Sources/Views/MusicDiggingViewController.swift:68; MusicSearch/Features/MusicDigging/Feature/Sources/MusicDiggingInteractor.swift:96-105`

### 주요 값 및 원문 표현식
- `헤더 타이틀 'Digging', 실패 에러 메시지 '추천 곡을 불러오지 못했습니다.'`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-25 디자인 시스템 이전에 따른 근거 코드 위치 갱신 (규칙 변경 없음)`
- `2026-12-25 폐기: MusicDigging 화면은 2026-12-12에 삭제됨(9a351ae1, #46) (#109, #117)`
</details>
