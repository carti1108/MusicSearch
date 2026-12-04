# [SRC-007] Last.fm 페이징 변환 및 더미 이미지 필터

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | Last.fm 데이터 저장소 (`TrackRepositoryImpl`, `LastFMAPI`) | `Features/TrackSearch/Shared/Data` | 2026-12-04 |

---

## 1. 정책 개요
Last.fm API의 1 기반 페이지 규격 변환 공식과, **기본 플레이스홀더 스타 이미지 해시 필터링 및 HTTPS 강제 규칙**을 규정합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 처리 규격 | 세부 내용 |
| :--- | :--- | :--- |
| **페이징 공식** | `page = (offset / limit) + 1` | 0 기반 오프셋을 1 기반 페이지 번호로 변환 |
| **더미 이미지 필터** | `2a96cbd8b46e442fc41c2b86b821562f` 해시 제외 | Last.fm 기본 별모양 더미 플레이스홀더를 nil 처리 |
| **우선순위 및 프로토콜** | `extralarge` 우선 채택, **HTTPS 강제** | `http://` URL을 `https://`로 변환 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- Last.fm의 못생긴 기본 별모양 이미지가 필터링되어 앱의 세련된 기본 플레이스홀더가 대신 노출됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 유효 이미지가 없으면 썸네일 nil 유지
- **연관 정책 / 안건**:
- [SRC-003: 1회 검색 페이징 크기](./SRC-003-search-pagination-limit.md)
- [SRC-011: 검색 셀 레이아웃](./SRC-011-search-cell-layout-prefetching.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Shared/Data/Sources/TrackRepositoryImpl.swift:29, 74-76, 93-107; MusicSearch/Core/Infrastructure/LastFM/LastFMAPI.swift:47-54`

### 주요 값 및 원문 표현식
- `제외 해시 '2a96cbd8b46e442fc41c2b86b821562f', 검색 API 캐시 .disk, 상세 API 캐시 .memory`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-04 폐기: 외부 검색을 iTunes Search 단일 출처로 전환하고 Last.fm 제거 (ADR-0018)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
