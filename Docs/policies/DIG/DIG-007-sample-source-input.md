# [DIG-007] 샘플 원곡 입력

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 기록 시트 (새 기록·수정) | `Shared/Core/Domain/Archive`, `Shared/Features/ArchiveEditor`, `MusicSearch/Screens/Sources/ArchiveEditor`, `MusicSearch/Platform/Sources/Archive` | 2026-12-25 |

---

## 1. 정책 개요
기록한 곡이 샘플링한 원곡을 사용자가 직접 적어 두고, 디깅할 때 단서로 씁니다.

---

## 2. 상세 규칙 및 기준
| 규격 ID | 항목 | 규칙 |
| :--- | :--- | :--- |
| **[DIG-007-A]** | **입력 위치** | 기록 시트에 `샘플 원곡` 칸을 둔다 |
| **[DIG-007-B]** | **입력 방법** | 사용자가 직접 적는다. 앱이 샘플을 자동으로 찾거나 채우지 않는다. LLM도 쓰지 않는다 |
| **[DIG-007-C]** | **필수 여부** | 선택 입력이다. 비워도 저장할 수 있다. 필수 입력값은 [ARC-001](../ARC/ARC-001-new-track-input-validation.md) 그대로다 |
| **[DIG-007-D]** | **쓰임** | 적어 둔 샘플 원곡은 디깅의 단서 갈래가 된다([DIG-003-C](./DIG-003-clue-digging-flow.md)) |
| **[DIG-007-E]** | **이전 기록** | 이 칸이 생기기 전에 남긴 기록은 비어 있는 채로 둔다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 새 기록과 수정 모두에서 적고 고칠 수 있습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-DIG-002: 샘플 원곡 칸의 형식](../open-questions.md)
- [ARC-002: 신규 트랙 기본값](../ARC/ARC-002-default-metadata-values.md)
- [ARC-004: 기록 수정](../ARC/ARC-004-track-edit-mode-handling.md)
- [ARC-020: 기록 시트 닫기 확인](../ARC/ARC-020-editor-dismiss-confirmation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- (구현 예정) 기록의 샘플 원곡 필드(`ArchiveSchemaV4`)와 기록 시트의 칸 (#118)

### 주요 값 및 원문 표현식
- `칸 이름 = 샘플 원곡`

### 검증 방법
- (구현 예정) 샘플 원곡 저장·수정 테스트, 이전 기록이 그대로 남는지 (#118)

### 비고
- `없음`

### 변경 이력
- `2026-12-25 제정: 기록 시트에 샘플 원곡 칸, 자동 조회·LLM 없음 (#109, #117)`
</details>
