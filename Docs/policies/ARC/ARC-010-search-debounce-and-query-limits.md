# [ARC-010] 보관함 내 검색 및 외부 음원 메타데이터 검색 디바운스

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 검색 (`ArchiveSearchFeature`, `ArchiveTrackSearchFeature`) | `Features/Archive/ArchiveSearch` | 2026-12-15 |

---

## 1. 정책 개요
보관함 내부 트랙을 검색할 때와, 신규 등록 시 백엔드를 거친 Spotify에서 곡·앨범을 검색할 때([ADR-0025](../../adr/ADR-0025-spotify-search-via-backend-until-release.md))의 **디바운스(Debounce) 시간 및 검색 결과 수량 제한**을 규정합니다.

---

## 2. 상세 규칙 및 기준
| 검색 유형 | 대상 데이터 | 디바운스 시간 | 검색 조건 및 페이징 제한 |
| :--- | :--- | :---: | :--- |
| **보관함 로컬 검색** | SwiftData 저장 항목 | **300ms** | 곡명, 아티스트, 장르명 부분 일치 검색 |
| **외부 곡 검색** | 백엔드 `GET /api/v1/search/tracks?q=&market=` (Spotify) | **500ms** | 1회 최대 **20건 제한**. Spotify `limit=10`으로 `offset` 0·10 두 페이지를 동시에 받아 합친다 |
| **외부 앨범 검색** | 백엔드 `GET /api/v1/search/albums?q=&market=` (Spotify) | **500ms** | 1회 최대 **20건 제한** (곡과 같은 두 페이지). 앨범을 고르면 백엔드 `GET /api/v1/search/albums/{id}/tracks`로 수록곡 조회 |
| **국가** | Spotify `market` 파라미터 | - | 기기 지역으로 검색한다. 다른 국가로 다시 검색하지 않는다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 검색창에 글자를 입력하는 동안에는 요청이 대기하며, 입력이 멈춘 후 지정된 디바운스 시간이 경과하면 검색이 실행됩니다.
- 검색 결과가 0건일 경우 화면 중앙에 안내 문구가 노출됩니다:
  > **안내 문구**: `검색 결과가 없습니다.`
- 외부 검색 출처는 백엔드를 거친 Spotify 하나이며 다른 출처로 넘어가는 폴백은 없습니다. 호출이 실패해도 같은 안내 문구를 노출합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [SRC-002: 검색 디바운스 공통 정책](../SRC/SRC-002-search-input-debounce.md)
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)
- [ADR-0025: 공개 배포 전까지 곡·앨범 검색을 백엔드 경유 Spotify로](../../adr/ADR-0025-spotify-search-via-backend-until-release.md) (ADR-0018 대체, 배포 때 MusicKit 전환 #98)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveSearch/Sources/TCA/ArchiveSearchFeature.swift:59-70; MusicSearch/Features/Archive/ArchiveTrackSearch/Sources/TCA/ArchiveTrackSearchFeature.swift:69-80`
- 외부 검색(신규 스택): 포트 `Shared/Core/Domain/Search/Sources/Interfaces/Services/MusicCatalog.swift`, 백엔드 구현 `Shared/Core/Data/Search/Sources/BackendMusicCatalog.swift` (provider `spotify`, 기기 지역 대문자를 `market`으로), 요청 `Shared/Core/Infrastructure/Search/Sources/SearchRemoteDataSourceImpl.swift`. 미리듣기 주소 찾기에만 iTunes 구현 `ITunesMusicCatalog`를 남긴다 (COM-009-H)
- 백엔드: 검증·20건 `Back/domain/.../search/SearchCatalogUseCase.kt`, Spotify 어댑터 `Back/infrastructure/.../spotify/SpotifyMusicSearchSource.kt` (10건 페이지 2개 동시, 겹치는 id 제거, 401 재발급 1회, 둘째 페이지 실패 시 첫 페이지만), API `Back/api/.../search/SearchController.kt`
- 외부 검색 화면 로직(신규 스택): `Shared/Features/Search/Sources/SearchInteractor.swift` (디바운스 500ms, 0건·실패 안내 문구), `Shared/Core/Domain/Search/Sources/UseCases/SearchCatalogUseCaseImpl.swift` (#41)

### 주요 값 및 원문 표현식
- `로컬 검색 디바운스 300ms, 외부 곡·앨범 검색 디바운스 500ms (각 1회 20건), iTunes country = 기기 지역, 400 또는 0건이면 US로 1회 재검색`

### 검증 방법
- `Shared/Features/Search/Tests/SearchInteractorTests`(499ms까지 미호출·500ms에 호출, 연속 입력 1회 호출, 0건·실패 안내 문구), `Shared/Core/Domain/Search/Tests/SearchCatalogUseCaseTests`

### 비고
- `open-question OQ-ARC-005 관련 (최근 검색어 추가 누락 버그)`

### 변경 이력
- `2026-12-15 외부 검색 출처를 iTunes에서 백엔드 경유 Spotify로 변경(각 20건 = 10건×2페이지, 국가는 market), 배포 때 MusicKit으로 전환 예정 (ADR-0025, #98)`
- `2026-12-15 구현 근거 코드 갱신: 백엔드 Spotify 검색과 Shared BackendMusicCatalog (ADR-0025)`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 검색 화면 Interactor와 유스케이스 (#41)`
- `2026-12-04 구현 근거 코드 추가: Shared MusicCatalog 포트와 iTunes 구현 (#40)`
- `2026-12-04 스토어 국가 규칙 개정: 400 또는 0건이면 US로 1회 재검색 (kr 스토어가 200·0건을 돌려줘 미지원 판정이 안 됨, #40)`
- `2026-12-04 외부 검색 출처를 Spotify에서 iTunes Search로 변경, 앨범 검색과 스토어 국가 규칙 추가 (ADR-0018)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
