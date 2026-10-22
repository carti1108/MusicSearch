# [SET-001] Spotify 계정 연동 및 연동 해제 동작

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 설정 화면 (`Settings`) | `Features/Settings` | 2026-10-15 |

---

## 1. 정책 개요
설정 화면에서 사용자가 **Spotify OAuth 계정을 연동하거나, 별도 확인 없이 즉시 연동을 해제하여 토큰을 파기**하는 인터랙션 규정을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 계정 연동 상태 | 화면 노출 UI 컴포넌트 | 탭 시 동작 |
| :--- | :--- | :--- |
| **미연동 (`disconnected`)** | `Spotify 계정 연동` 셀 | Spotify 웹 OAuth 인증 웹뷰 오픈 |
| **연동 완료 (`connected`)** | 프로필 이미지, 닉네임, **`Connected` 녹색 뱃지**, `연동 해제` 버튼 | 프로필 정보 표시 |
| **연동 해제 탭 시** | 즉시 토큰 파기 후 **미연동 상태로 복귀** | **확인 팝업 없이 즉시 해제** |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 연동 성공 시 녹색 뱃지와 함께 사용자 프로필이 즉시 렌더링됩니다.
- [연동 해제] 버튼을 탭하면 지체 없이 계정 토큰이 삭제되고 미연동 상태로 리셋됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 프로필 정보 조회 실패 시 미연동(`.disconnected`) 상태로 폴백
- **연관 정책 / 안건**:
- [OQ-SET-001: 일반 설정 항목 부재 검토](../open-questions.md#oq-set-001-설정-화면-일반-설정-항목-부재-set-001)
- [ARC-011: Spotify 플레이리스트 내보내기 연동](../ARC/ARC-011-spotify-exclusive-playlist-export.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Settings/Sources/SettingsFeature.swift:60-105; MusicSearch/Features/Settings/Sources/SettingsView.swift:21-88`

### 주요 값 및 원문 표현식
- `해당 없음`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-SET-001 관련 (캐시 삭제/앱 버전 등 일반 설정 메뉴 추가 검토 중)`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
