# [ARC-018] 보관함 클라이언트-서버 동기화 (Local-First Archive Synchronization)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 전 피처(등록/수정/삭제), 네트워크 오프라인-온라인 전환, 계정 연동 | `Features/Archive`, `MusicSearch-Back (domain/archive)` | 2026-10-22 |

---

## 1. 정책 개요
사용자가 보관한 곡, 작성한 메모, 부여한 커스텀 태그 데이터의 **영구성(기기 변경·재설치 시 복구)**과 **다중 기기 동기화**, 그리고 **자체 추천 엔진([REC-001](../REC/REC-001-recommendation-engine.md))으로의 데이터 피드백**을 위해 보관함을 백엔드(Spring Boot + PostgreSQL)와 양방향 동기화합니다.
오프라인 환경에서도 0.1초 즉시 반응성을 100% 보장하기 위해 **Local-First(로컬 우선 쓰기/읽기 + 백그라운드 델타 동기화)** 방식을 채택합니다.

---

## 2. 상세 규칙 및 기준

| 구분 | 규칙 및 동작 기준 | 상세 수치 / 제약 |
| :--- | :--- | :--- |
| **Local-First 원칙** | 모든 등록, 수정, 삭제는 기기 로컬 SwiftData에 0.1초 내 즉시 반영(낙관적 UI) | 지연 시간 0ms 체감 |
| **오프라인 큐 & 델타 동기화** | 오프라인 중 변경분은 로컬 큐(`pendingSync`)에 적재되며, 온라인 복구 시 마지막 동기화 시점(`lastSyncedAt`) 이후의 변경분만 전송 | 재시도 3회 지수 백오프 (1s, 2s, 4s) |
| **충돌 해결 (LWW)** | 다중 기기나 오프라인 수정으로 동일 곡 충돌 발생 시, `updatedAt` 타임스탬프가 최신인 데이터를 최종 반영 | 밀리초 단위 타임스탬프 비교 |
| **삭제 처리 (Soft Delete)** | 삭제 시 UI에서는 즉시 숨기되, 내부적으로 `isDeleted = true` 톰스톤을 서버에 전송하여 타 기기로 삭제 이벤트 전파 | 서버 톰스톤 보존 30일 후 물리 삭제 |
| **최초 계정 연동 (Bulk Sync)** | 로컬 SwiftData에 기저장된 보관곡 전량을 서버 계정으로 자동 일괄 업로드하여 서버 데이터와 병합 | 최대 100곡 단위 청크 분할 전송 |

---

## 3. 사용자 인터랙션 및 시스템 동작

1. **백그라운드 동기화 실패 시**:
   * 네트워크 일시 오류 또는 오프라인 상태일 때 팝업이나 알럿을 띄우지 않고 **무음(Silent) 처리**하여 사용자의 앱 탐색을 방해하지 않습니다.
   * 네트워크 복구 시 백그라운드 워커가 자동으로 큐를 비웁니다.
2. **동기화 완료 피드백**:
   * 온라인 상태에서 백그라운드 동기화가 성공하면 상단 상태바 또는 보관함 헤더에 **'동기화 완료' 인디케이터를 1초간 노출**한 후 사라집니다.
3. **최초 대량 동기화 진행 시**:
   * 기저장된 곡이 많아 최초 동기화가 진행 중일 때는 보관함 상단에 비간섭형 텍스트로 진행 상태를 안내합니다:
     > `기존 보관곡을 서버와 동기화하는 중입니다... ({current}/{total})`

---

## 4. 예외 및 연관 정책
- **예외 사항**: 오프라인 상태에서도 보관함의 모든 CRUD(추가/조회/수정/삭제)는 정상 작동해야 합니다.
- **연관 정책 / 안건**:
  - [ARC-003: 중복 저장 및 용량](./ARC-003-duplicate-save-and-unlimited-quota.md) (서버 식별자 매핑)
  - [ARC-005: 스와이프 즉시 삭제](./ARC-005-swipe-immediate-deletion.md) (Soft Delete 톰스톤 연계)
  - [ARC-016: 전역 무충돌 원터치 보관 제스처](./ARC-016-no-collision-one-touch-bookmark.md) (0.1초 즉시성 보장)
  - [ARC-017: 자유 커스텀 태그 시스템](./ARC-017-custom-tagging-system.md) (태그 메타데이터 동기화)
  - [ADR-0006: Local-First 보관함 동기화](../../adr/ADR-0006-local-first-archive-sync.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- iOS: `MusicSearch/Features/Archive/Shared/Data/Sources/SDArchivedTrack.swift` (스키마 v2: `updatedAt`, `isDeleted`, `syncStatus` 추가)
- iOS: `MusicSearch/Features/Archive/Shared/Data/Sources/ArchiveRepositoryImpl.swift`
- iOS 신규: `MusicSearch/Core/Sync/ArchiveSyncManager.swift`
- Backend: `MusicSearch-Back/domain/src/main/kotlin/com/musicsearch/domain/archive/`
- Backend: `MusicSearch-Back/api/src/main/kotlin/com/musicsearch/api/archive/ArchiveSyncController.kt`

### 주요 값 및 제약식
- `재시도 횟수 = 3회`, `백오프 간격 = 1s, 2s, 4s`, `톰스톤 보존기간 = 30일 (2592000s)`, `벌크 청크 크기 = 100건`

### 검증 방법
- `ArchiveSyncUseCaseTests` (오프라인 큐 적재 및 온라인 복구 시 델타 전송 단위 테스트)
- `ArchiveSyncServiceTest` (백엔드 LWW 충돌 해결 및 톰스톤 삭제 통합 테스트)

### 비고
- 추천 엔진 `REC-001`의 유저 선호 데이터 수집 파이프라인으로 활용됨.

### 변경 이력
- `2026-10-22 Local-First 보관함 동기화 정책 확정 등록`
</details>
