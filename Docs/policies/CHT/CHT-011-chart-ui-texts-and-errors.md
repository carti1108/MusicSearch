# [CHT-011] 차트 사용자 안내 및 에러 문구 규정

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 차트 UI (`ChartViewController`, `ChartInteractor`) | `Features/Chart/Feature` | 2026-10-15 |

---

## 1. 정책 개요
차트 화면의 네비게이션 타이틀, 대형 헤더 카피, 데이터 로드 실패 알럿 문구를 표준 규정합니다.

---

## 2. 상세 규칙 및 기준
| 노출 위치 | 표준 문구 | UI 컴포넌트 |
| :--- | :--- | :--- |
| **네비게이션 타이틀** | `Chart` | 상단 네비게이션 바 |
| **메인 헤더 카피** | `지금 가장 뜨거운` <br/> `트랙과 아티스트` | 포디움 상단 대형 라벨 |
| **에러 알럿** | 타이틀: `오류`<br/>본문: `차트 정보를 불러오지 못했습니다.`<br/>버튼: `[재시도]`, `[취소]` | 시스템 팝업 다이얼로그 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 네트워크 에러 시 알럿이 표시되며, [재시도]를 누르면 현재 탭의 캐시를 비우고 다시 호출합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [COM-002: 전역 에러 알럿 프레젠테이션 표준](../COM/COM-002-global-error-presentation-standard.md)
- [CHT-003: 새로고침 캐시 무효화](./CHT-003-refresh-cache-invalidation-scope.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Chart/Feature/Sources/Views/ChartViewController.swift:120, 128, 202; MusicSearch/Features/Chart/Feature/Sources/ChartInteractor.swift:148`

### 주요 값 및 원문 표현식
- `네비게이션 타이틀: 'Chart', 헤더 타이틀: '지금 가장 뜨거운\n트랙과 아티스트', 알럿 본문: '차트 정보를 불러오지 못했습니다.', 버튼: '재시도', '취소'`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
