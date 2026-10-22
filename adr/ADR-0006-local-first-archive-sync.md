# [ADR-0006] Local-First 보관함 동기화 및 오프라인-온라인 일관성 보장

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-10-22 | `MusicSearch` (iOS), `MusicSearch-Back` (Backend) | [ARC-018](../policies/ARC/ARC-018-archive-client-server-sync.md), [ARC-003](../policies/ARC/ARC-003-duplicate-save-and-unlimited-quota.md), [ARC-005](../policies/ARC/ARC-005-swipe-immediate-deletion.md), [ARC-016](../policies/ARC/ARC-016-no-collision-one-touch-bookmark.md), [ARC-017](../policies/ARC/ARC-017-custom-tagging-system.md), [REC-001](../policies/REC/REC-001-recommendation-engine.md) |

---

## 1. 배경
현재 `MusicSearch` 보관함 데이터(`SDArchivedTrack`)는 기기 로컬의 `SwiftData`에만 저장되어 있어 다음과 같은 치명적인 한계가 존재했습니다:
1. **데이터 영구 유실**: 앱 삭제나 기기 변경 시 사용자가 축적한 모든 음악 기록(보관곡, 메모, 커스텀 태그)이 소실됨.
2. **다중 기기 동기화 부재**: iPhone, iPad 등 복수 기기 간 동기화가 불가능함.
3. **자체 추천 엔진([REC-001](../policies/REC/REC-001-recommendation-engine.md))과의 단절**: 백엔드가 사용자의 보관/청취 데이터를 알지 못해 개인화된 음악 추천 벡터를 형성할 수 없음.
4. **네트워크 지연과 UX 저해 위험**: 백엔드 DB로만 이관할 경우, 네트워크 호출 지연(RTT)으로 인해 0.1초 원터치 보관([ARC-016](../policies/ARC/ARC-016-no-collision-one-touch-bookmark.md)) 경험이 손상되고 오프라인 시 보관함 조회가 불가능해짐.

---

## 2. 결정

1. **Local-First(로컬 퍼스트) 동기화 아키텍처 채택**:
   - UI의 단일 진실 공급원(SSOT)은 기기 로컬의 **SwiftData**로 유지합니다.
   - 모든 사용자 입력(보관, 태그 편집, 삭제)은 0ms 지연으로 로컬에 즉시 커밋되어 UI가 갱신됩니다.
   - 백그라운드 워커(`ArchiveSyncManager`)가 네트워크 연결 시 `MusicSearch-Back` REST API와 비동기 양방향 델타 동기화를 수행합니다.

2. **LWW (Last-Write-Wins) 충돌 해결**:
   - 동일 곡에 대해 다중 기기나 오프라인 수정 충돌이 발생할 경우, 밀리초 단위 `updatedAt` 타임스탬프를 비교하여 가장 최신 값을 최종 반영합니다.

3. **Soft Delete 및 30일 톰스톤(Tombstone) 메커니즘**:
   - 보관곡 삭제 시 로컬 UI에서는 즉시 제거되나, 레코드에 `isDeleted = true` 플래그를 달아 서버로 동기화합니다.
   - 서버 DB는 30일간 톰스톤을 보존하여 타 기기로 삭제 이벤트를 전파한 후 영구 삭제(Hard Delete) 배치 처리를 수행합니다.

4. **최초 계정 연동 시 벌크 업로드(Bulk Sync)**:
   - 기존 사용자가 로컬 기기에만 보유하고 있던 보관곡 데이터를 로그인/계정 연동 시점에 서버로 일괄 업로드(100건 단위 청크)하여 서버 데이터베이스와 자동 병합합니다.

5. **백엔드 영구 저장소(PostgreSQL) 도입**:
   - [ADR-0001](./ADR-0001-bff-and-redis-cache.md) 5절에 예고된 바와 같이, 유저 영구 데이터 관리를 위해 `MusicSearch-Back`에 PostgreSQL RDB를 추가 도입합니다.

---

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **순수 서버 의존 (Server-Only)** | 클라이언트-서버 동기화 로직 불필요, 단순한 CRUD | 네트워크 지연으로 0.1초 보관 UX 손상, 오프라인 시 보관함 접근 완전 불가 |
| **CRDT (Conflict-free Replicated Data Types)** | 수학적으로 완전한 무충돌 동기화 보장 | 음악 보관함 데이터(단순 메타데이터, 태그 배열, 메모) 특성상 오버엔지니어링이며 모바일 저장소/연산 오버헤드 큼 |
| **WebSocket / 실시간 소켓 동기화** | 변경 사항 즉각 전파 | 모바일 배터리/백그라운드 제약 및 소켓 연결 유지 비용 과다. REST 기반 백그라운드 델타 동기화로 충분 |
| **Local-First + LWW + REST (채택)** | 0ms 반응성, 오프라인 완전 지원, 단순하고 검증된 충돌 해결 | 타임스탬프 동기화 및 톰스톤 관리 비용 수반 (허용 가능한 수준) |

---

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 기기 변경 시 완전 복구, 오프라인 100% 동작, 0.1초 원터치 보관 UX 보존, 추천 엔진에 유저 선호 데이터 제공 |
| **감수하는 것** | SwiftData 스키마 마이그레이션(`SDArchivedTrack` v2: `updatedAt`, `isDeleted`, `syncStatus`) 필요 |
| **감수하는 것** | 백엔드에 PostgreSQL RDB 컨테이너 및 엔티티/마이그레이션 관리 부담 추가 |
| **감수하는 것** | 다중 기기 동시 수정 시 밀리초 단위 클럭 오차로 인한 LWW 덮어쓰기 가능성 (음악 보관함 도메인 특성상 영향 극히 미미) |

---

## 5. 아키텍처 및 동기화 시퀀스

```mermaid
sequenceDiagram
    autonumber
    actor User as 사용자
    participant UI as Archive View
    participant LocalDB as SwiftData (SDArchivedTrack)
    participant SyncManager as ArchiveSyncManager
    participant Backend as MusicSearch-Back (Spring Boot)
    participant DB as PostgreSQL

    User->>UI: 곡 보관 / 태그 수정 / 삭제
    UI->>LocalDB: 즉시 로컬 반영 (0ms, syncStatus = .pending)
    UI-->>User: 즉각적인 UI 반응 (낙관적 갱신)

    Note over SyncManager: 네트워크 온라인 감지 (NWPathMonitor)
    SyncManager->>LocalDB: pending 상태 델타 데이터 조회
    SyncManager->>Backend: POST /api/v1/archive/sync (Delta Payload)

    Backend->>DB: LWW 타임스탬프 검증 및 Soft Delete 반영
    DB-->>Backend: 트랜잭션 커밋 완료
    Backend-->>SyncManager: 200 OK (서버 신규 델타 데이터 반환)

    SyncManager->>LocalDB: 로컬 syncStatus = .synced 갱신 및 서버 델타 병합
    SyncManager-->>UI: 상태바 1초 인디케이터 (동기화 완료)
```

---

## 6. 향후 과제
- `SDArchivedTrack` 스키마 마이그레이션 플랜 수립 및 CoreData / SwiftData V2 Schema 정의.
- `MusicSearch-Back` PostgreSQL 도커 컴포즈 서비스 정의 및 Spring Data JPA 엔티티 매핑.
- 추천 엔진(`REC-001`)과 연동하여 사용자 보관함 태그 및 재생 횟수를 벡터화하는 배치 파이프라인 구축.
