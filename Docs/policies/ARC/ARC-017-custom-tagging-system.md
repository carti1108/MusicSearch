# [ARC-017] 자유 커스텀 태그 시스템 및 스마트 폴더 연계 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 입력/수정, 보관함 메인 필터링, 스마트 폴더 탭, 플레이리스트 내보내기 | `Features/Archive`, `Core/Storage` | 2026-12-07 |

---

## 1. 정책 개요
기존의 13개 고정된 프리셋 장르(`PredefinedGenre`) 선택 제한을 폐지하고, 세부 장르·레이블·무드·상황 등 사용자가 원하는 어떠한 문자열이든 `#` 접두어를 기반으로 자유롭게 등록하고 관리할 수 있는 **무제한 커스텀 해시태그 체계**를 규정합니다.
이와 연계하여 보관함 메인 화면에서 태그별 원터치 가로 스크롤 필터링을 지원하고, 기존에 예약되어 있던 `FolderType.custom` 스마트 폴더를 활성화하여 태그별 자동 집계 및 **Spotify 플레이리스트 원클릭 내보내기(Export)**를 연동합니다.

---

## 2. 태그 입력 및 데이터 규격 (Tagging Rules)

| 규격 ID | 규칙 항목 | 세부 내용 및 제약 기준 | 시스템 동작 / 기본값 |
| :--- | :--- | :--- | :--- |
| **[ARC-017-A]** | **무제한 커스텀 해시태그** | 세부 장르, 레이블, 분위기, 감상 상황 등 사용자가 원하는 임의의 문자열 태그를 무제한 등록 가능 | 태그 입력 시 자동으로 `#` 접두어가 부여되며 공백/특수문자는 정규화 처리 |
| **[ARC-017-B]** | **즉시 보관 시 미니 태그 팝오버** | [ARC-016](./ARC-016-no-collision-one-touch-bookmark.md)을 통해 즉시 보관 시, 하단에 1.5초간 슬림한 팝오버 노출 | 최근 사용 태그 또는 추천 태그 칩을 원터치로 부여 가능 (선택하지 않고 1.5초 경과 시 기본 메타데이터로 저장 완료) |
| **[ARC-017-C]** | **태그 필터 위치** | 보관함 메인 칩 줄에는 태그를 두지 않는다([ARC-009](./ARC-009-multi-genre-filter-and-condition.md) 홈 칩 줄). 태그 필터는 **필터 시트**와 스마트 폴더 **내 태그** 탭에서 제공 | 예: 필터 시트의 `#새벽감성 18`, `#드라이브 12` 칩. 탭 시 해당 태그 보유 곡 즉시 필터링 |
| **[ARC-017-D]** | **FolderType.custom 스마트 폴더 활성화** | 폴더 화면(`ArchiveFolderView`)의 '내 태그' 탭을 활성화하여 태그별 스마트 폴더 타일 자동 생성 | 각 태그 폴더 상세에서 [ARC-011](./ARC-011-spotify-exclusive-playlist-export.md) 규격에 맞춰 Spotify 플레이리스트 내보내기 지원 |

---

## 3. 데이터 구조 및 마이그레이션 규칙

1. **도메인 엔티티 모델**:
   - `TrackTag`: `id (UUID)`, `name (String)`, `createdAt (Date)`
   - `SDArchivedTrack`: 기존 `genres: [String]` 구조를 유지하면서 커스텀 해시태그 목록을 포괄하거나, 다대다 관계의 태그 엔티티와 양방향 매핑을 지원합니다.
2. **하위 호환성 (V1 $\rightarrow$ V2 마이그레이션)**:
   - 기존에 저장되어 있던 13개 `PredefinedGenre` 데이터는 자동으로 `#{장르명}` 형태의 커스텀 태그로 무손실 마이그레이션됩니다.
3. **태그 삭제 및 병합**:
   - 특정 곡에서 태그를 제거해도 다른 곡에 해당 태그가 남아있다면 전체 태그 목록에서는 유지됩니다.
   - 모든 곡에서 특정 태그가 제거된 경우(참조 카운트 0), 스마트 폴더 타일 및 태그 필터 바에서 자동 소멸합니다.

---

## 4. 예외 및 연관 정책
- **특수문자 및 길이 제한**: 태그 1개당 최대 길이는 공백 제외 20자이며, `#` 기호 외의 특수문자는 자동 정제됩니다.
- **연관 정책 / 안건**:
  - [ARC-015: 13종 기본 추천 장르 및 메타데이터 범위](./ARC-015-predefined-genres-metadata-scope.md) (커스텀 태그로 전면 확장 및 흡수)
  - [ARC-016: 전역 무충돌 원터치 보관 제스처](./ARC-016-no-collision-one-touch-bookmark.md) (미니 태그 팝오버 연계)
  - [ARC-018: 보관함 클라이언트-서버 동기화](./ARC-018-archive-client-server-sync.md) (태그 목록 서버 동기화)
  - [ADR-0005: 커스텀 태깅 및 무충돌 원터치 보관 아키텍처](../../adr/ADR-0005-custom-tags-and-no-collision-bookmark.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- iOS: `MusicSearch/Features/Archive/Shared/Data/Sources/SDArchivedTrack.swift` (태그 모델 확장)
- iOS: `MusicSearch/Features/Archive/Shared/Domain/Sources/Entities/TrackTag.swift`
- iOS: `MusicSearch/Features/Archive/Presentation/Views/ArchiveView.swift` (가로 스크롤 태그 바)
- iOS: `MusicSearch/Features/Archive/Presentation/Views/ArchiveFolderView.swift` (`FolderType.custom` 탭 활성화)
- iOS: `MusicSearch/Features/Archive/Presentation/Views/Components/MiniTagPopoverView.swift` (즉시 보관 후 1.5초 미니 팝오버)

### 태그 분류 및 스마트 폴더 파이프라인
```mermaid
flowchart LR
    A[음악 탐색<br/>디깅 / 날씨 / 차트 / 검색] -->|더블탭 or 스와이프| B[0.1초 즉시 보관<br/>SwiftData SDArchivedTrack]
    B --> C{태그 분류}
    C -->|세부장르 / 레이블 / 무드| D[자유 커스텀 태그 부여]
    D --> E[필터 시트 · 내 태그 폴더]
    D --> F[스마트 폴더: FolderType.custom]
    F --> G[Spotify 플레이리스트 원클릭 내보내기]
```

### 변경 이력
- `2026-12-07 ARC-017-C 태그 필터를 보관함 메인 칩 줄에서 필터 시트·내 태그 폴더로 이동 (#42)`
</details>
