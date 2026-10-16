# [COM-003] 전역 로딩 인디케이터 표준 규격

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 앱 전역 UI (`LoadingPresentable`) | `Core/Util` | 2026-10-15 |

---

## 1. 정책 개요
비동기 작업 중 사용자에게 시각적 대기 상태를 알리기 위한 **`LoadingPresentable` 표준 ActivityIndicator 규격**입니다.

---

## 2. 상세 규칙 및 기준
| 속성 | 표준 규격 | 비고 |
| :--- | :--- | :--- |
| **인디케이터 스타일** | `UIActivityIndicatorView.Style.medium` | 컴팩트한 중간 크기 |
| **색상 (Color)** | `.white` | 다크 테마 배경에 최적화된 화이트 |
| **숨김 속성** | `hidesWhenStopped = true` | 정지 시 자동으로 투명화되어 화면 점유 방지 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 네트워크 요청 시작 시 인디케이터가 회전하고, 데이터 수신 완료 또는 에러 발생 시 즉시 감춰집니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [COM-002: 전역 에러 알럿 표준](./COM-002-global-error-presentation-standard.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Core/Util/LoadingPresentable.swift:17-24`

### 주요 값 및 원문 표현식
- `UIActivityIndicatorView(style: .medium), color: .white, hidesWhenStopped = true`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
