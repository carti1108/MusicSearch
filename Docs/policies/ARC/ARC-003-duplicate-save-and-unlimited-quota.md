# [ARC-003] 트랙 중복 저장 허용 및 보관함 총 용량 무제한

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 데이터 저장소 (`ArchiveRepositoryImpl`, `AddArchiveFeature`) | `Features/Archive/Shared/Data` | 2026-12-07 |

---

## 1. 정책 개요
사용자가 이미 보관함에 저장한 곡을 다시 추가하더라도, **동일 곡 여부를 검사하지 않고 항상 새로운 고유 ID(UUID)를 발급하여 저장을 허용**합니다. 또한 로컬 저장소 총 용량 및 곡 수 제한을 두지 않습니다.

---

## 2. 상세 규칙 및 기준
| 정책 항목 | 허용 기준 | 비고 |
| :--- | :--- | :--- |
| **중복 곡 저장** | **무제한 허용** | 동일 아티스트/곡명이라도 매번 신규 `UUID`로 SwiftData에 독립 생성 |
| **보관함 총 용량** | **무제한 (No Quota)** | 단말 로컬 저장소 허용 한도까지 제한 없이 영구 보관 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 중복 트랙 저장 시 경고 알럿이나 중복 안내 팝업을 표시하지 않고 즉시 저장이 완료됩니다.
- 동일한 곡을 서로 다른 시점(청취일), 다른 평점, 다른 메모로 기록하는 다회 청취 로그 시나리오를 지원합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-ARC-001: 동일 곡 중복 저장 허용 검토](../open-questions.md#oq-arc-001-동일-곡-중복-저장-무제한-허용-arc-003)
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:233-260; MusicSearch/Features/Archive/Shared/Data/Sources/ArchiveRepositoryImpl.swift:125-129`
- iOS 셸(#43): `MusicSearch/Platform/Sources/Archive/ArchiveRepositoryImpl.swift` (UUID ID, 같은 곡이라도 새 ID면 따로 저장, 같은 ID를 다시 추가하면 `duplicateID`, UUID가 아닌 ID는 `ArchiveStoreError.invalidID`). 개수 제한 없음

### 주요 값 및 원문 표현식
- `중복 저장 무제한 허용, 총 용량 무제한`

### 검증 방법
- `MusicSearch/Platform/Tests/Archive/ArchiveRepositoryImplTests`: 중복 ID, UUID가 아닌 ID, 수정·삭제의 없는 ID

### 비고
- `open-question OQ-ARC-001 관련 (중복 저장 시 사용자 알림 제공 여부 기획 확인 중)`

### 변경 이력
- `2026-12-07 iOS 셸 SwiftData 저장소 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
