# [SRC-012] 트랙 선택 시 디깅 화면 전환 라우팅

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 검색 라우터 및 인터랙터 (`TrackSearchRouter`, `TrackSearchInteractor`) | `Features/TrackSearch/Feature` | 2026-10-15 |

---

## 1. 정책 개요
검색 결과에서 특정 곡을 탭했을 때 **씨앗 곡(seedTrack)으로 설정하여 MusicDigging Child RIB을 생성하고 푸시하는 라우팅 정책**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 라우팅 단계 | 호출 메서드 | 동작 내용 |
| :--- | :--- | :--- |
| **Child RIB 생성** | `attachMusicDigging(seedTrack:)` | 선택된 트랙을 시드로 주입하여 빌드 |
| **화면 전환** | `pushViewController(animated: true)` | 네비게이션 스택에 디깅 뷰 컨트롤러 푸시 |
| **메모리 해제** | `detachPoppedChildrenIfNeeded()` | 뒤로가기로 팝 시 메모리에서 Child RIB 완전 해제 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 검색된 트랙을 탭하면 매끄럽게 오른쪽에서 디깅 화면이 밀려들어옵니다.
- 뒤로가기를 누르면 디깅 리소스가 즉시 정리되어 메모리 누수가 발생하지 않습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [DIG-001: 시드 트랙 기반 연쇄 음악 탐색](../DIG/DIG-001-seed-based-recursive-digging.md)
- [RIBs 아키텍처 가이드](../../RIBs-Guide.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:70-72; MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchRouter.swift:61-82`

### 주요 값 및 원문 표현식
- `router?.attachMusicDigging(seedTrack: track) -> pushViewController(animated: true)`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
