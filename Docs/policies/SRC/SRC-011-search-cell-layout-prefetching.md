# [SRC-011] 검색 셀 레이아웃 규격 및 이미지 프리페칭

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 검색 결과 셀 (`TrackListCell`, `TrackSearchViewController`) | `Features/TrackSearch/Feature` | 2026-10-24 |

---

## 1. 정책 개요
트랙 리스트 셀의 **정밀 레이아웃 치수와 스크롤 성능을 위한 화면 밖 이미지 선제 캐싱(Prefetching) 및 취소 규격**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| UI 요소 | 치수 규격 | 비고 |
| :--- | :--- | :--- |
| **행 컴포넌트** | `DSTrackRow` regular | 디자인 시스템 공통 트랙 행 |
| **셀 최소 높이** | **88pt** | 아트 56 + 행 안쪽 상하 12씩 + 셀 상하 마진 4씩 |
| **앨범 아트워크** | **56 x 56pt** (코너 라운드 `8pt`) | `DSSize.artworkRegular`, `DSRadius.sm` |
| **행 안쪽 여백** | 좌우·상하 12pt | `DSSpacing.sm` |
| **셀 마진** | 상하 4pt, 좌우 16pt | `DSSpacing.xxs` / `DSSpacing.md` |
| **이미지 프리페칭** | `ImagePrefetcher` 화면 밖 선제 로드 | 화면 스크롤 반경 밖 이탈 시 즉시 취소 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 빠른 속도로 스크롤을 내리더라도 프리페칭을 통해 앨범 커버 이미지가 깜빡임(Blink) 없이 즉시 노출됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 이미지 URL이 없는 경우 앱 기본 음표 플레이스홀더 노출
- **연관 정책 / 안건**:
- [COM-001: 원격 이미지 로딩 재시도](../COM/COM-001-remote-image-loading-retry.md)
- [SRC-007: Last.fm 더미 이미지 필터](./SRC-007-lastfm-pagination-dummy-filter.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackListCell.swift:15-31; MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackSearchViewController.swift:200-216`

### 주요 값 및 원문 표현식
- `DSTrackRow(size: .regular)`, `.margins(.horizontal, DSSpacing.md)`, `.margins(.vertical, DSSpacing.xxs)` — 아트 56x56pt(r8), 행 안쪽 12pt, 셀 최소 높이 88pt

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-24 디자인 시스템 이전: DSTrackRow regular 기준으로 변경 (아트 60→56pt, r12→8, 최소 높이 80→88pt, 셀 상하 마진 6→4pt, 행 안쪽 여백 12pt 추가)`
</details>
