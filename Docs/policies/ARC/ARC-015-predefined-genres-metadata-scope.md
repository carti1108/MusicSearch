# [ARC-015] 13종 기본 추천 장르 및 곡 메타데이터 범위

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 장르 도메인 및 메타데이터 (`PredefinedGenre`, `AddArchiveFeature`) | `Features/Archive/Shared/Domain` | 2026-10-15 |

---

## 1. 정책 개요
앱 초기 설치 시 기본 제공되는 **13종 프리셋 장르 목록**과 사용자 정의 커스텀 장르의 확장 규칙, 그리고 Spotify 앨범 타입의 한글 매핑 규격을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 구분 | 목록 및 매핑 규칙 |
| :--- | :--- |
| **13종 기본 추천 장르** | `Pop`, `Rock`, `Jazz`, `Classical`, `Hip-Hop`, `R&B`, `Electronic`, `Indie`, `K-Pop`, `J-Pop`, `City Pop`, `Acoustic`, `Ambient` |
| **커스텀 장르 확장** | 사용자가 수기 입력한 장르는 자동 저장되어 이후 자동완성 및 필터 칩 목록에 합산 제공 |
| **앨범 유형 (`albumType`) 매핑** | `album` → **정규**, `single` → **싱글**, `compilation`/`ep` → **EP**, 기타 → **기타** |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 트랙 추가 화면에서 장르 입력 시 13종 기본 장르가 추천 칩으로 노출됩니다.
- 이미 입력된 커스텀 장르가 있다면 기본 장르 뒤에 이어서 추천 칩으로 나타납니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)
- [ARC-009: 다중 장르 필터링](./ARC-009-multi-genre-filter-and-condition.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/Shared/Domain/Sources/PredefinedGenre.swift:10-44; MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:123-134`

### 주요 값 및 원문 표현식
- `13종 기본 장르: Pop, Rock, Jazz, Classical, Hip-Hop, R&B, Electronic, Indie, K-Pop, J-Pop, City Pop, Acoustic, Ambient`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
