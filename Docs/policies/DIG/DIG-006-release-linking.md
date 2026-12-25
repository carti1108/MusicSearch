# [DIG-006] 기록과 외부 발매 연결

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 기록 시트와 크레이트의 `여기서 디깅` | `Shared/Core/{Domain,Data,Infrastructure}/Search`, `Shared/Core/Domain/Archive`, `Shared/Features/Digging` | 2026-12-25 |

---

## 1. 정책 개요
단서를 찾으려면 기록이 외부 데이터의 어느 발매인지 알아야 합니다. 이 연결은 기록할 때가 아니라 디깅을 시작할 때 합니다.

---

## 2. 상세 규칙 및 기준
| 규격 ID | 항목 | 규칙 |
| :--- | :--- | :--- |
| **[DIG-006-A]** | **연결하는 때** | 기록에서 `여기서 디깅`을 **처음** 누를 때. 기록을 저장할 때는 연결하지 않는다 |
| **[DIG-006-B]** | **후보 찾기** | 기록의 **제목, 아티스트, 앨범**으로 외부 발매 후보를 찾는다 |
| **[DIG-006-C]** | **후보가 하나로 확실할 때** | **아티스트와 앨범 이름이 모두 같은 발매가 하나뿐**이면 묻지 않고 자동으로 연결한다. 대소문자와 공백은 무시하고 비교한다 |
| **[DIG-006-D]** | **후보가 여러 개일 때** | 후보를 보여 주고 사용자가 고른다. 앱이 대신 고르지 않는다. 앨범 이름이 없는 기록이거나 이름이 같은 발매가 없어서 확실하지 않으면, 같은 아티스트의 후보가 하나뿐이어도 사용자가 고른다 |
| **[DIG-006-E]** | **저장** | 연결한 외부 발매 ID를 기록에 저장한다. 다음 디깅부터는 저장한 ID를 쓰고 다시 찾지 않는다 |
| **[DIG-006-F]** | **후보가 없을 때** | 오류로 다루지 않는다. `이 아티스트의 다른 앨범` 갈래는 빈 상태로 보이고, `샘플 원곡` 갈래는 그대로 쓸 수 있다 |
| **[DIG-006-G]** | **크레이트에 담은 곡** | 디깅에서 담을 때 이미 아는 **발매 ID와 아티스트 ID를 함께 담는다**. 담은 곡에서 `여기서 디깅`을 누르면 **발매 연결을 건너뛰고 바로 단서 갈래**로 간다. 둘 중 하나라도 없으면 B~F대로 찾고, 찾은 발매는 크레이트 항목에 저장하지 않는다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 자동으로 연결되면 바로 단서 갈래([DIG-003-C](./DIG-003-clue-digging-flow.md))로 넘어갑니다.
- 후보가 여러 개면 하나를 고른 뒤에 단서 갈래로 넘어갑니다.
- 후보가 없어도 단서 갈래로 넘어갑니다. 이때 아티스트 갈래만 비어 있습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 네트워크 실패와 요청 한도 초과는 후보 없음(DIG-006-F)과 다릅니다. 이때는 [DIG-003-I](./DIG-003-clue-digging-flow.md)의 문구와 `다시 시도`를 보입니다.
- **연관 정책 / 안건**:
- [COM-009-H: 미리듣기 URL 출처](../COM/COM-009-global-audio-preview.md) — iTunes 요청 한도를 같이 씀
- [DIG-004: 크레이트](./DIG-004-crate.md) — 담은 곡에서 다시 디깅(DIG-004-D)
- [ARC-004: 기록 수정](../ARC/ARC-004-track-edit-mode-handling.md) — 이미 연결된 플랫폼 ID는 수정해도 유지
- [ARC-019: 앨범-트랙 연결 아카이빙](../ARC/ARC-019-album-track-archive-and-anchor.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 발매 후보 찾기: `Shared/Core/Domain/Search/Sources/UseCases/FindReleaseUseCaseImpl.swift`, 결과 `Entities/ReleaseMatch.swift`, 이름 비교 `Entities/CatalogName.swift` (DIG-006-B·C·D·F)
- iTunes 요청 한도와 캐시: `Shared/Core/Infrastructure/Search/Sources/ITunesRemoteDataSourceImpl.swift`, `RequestLimiter.swift`, `ITunesResponseCache.swift`
- 외부 발매 ID를 넣는 키: `Shared/Core/Domain/Archive/Sources/Entities/PlatformIDKey.swift`의 `PlatformIDKey.release(provider:)`. 기록의 `platformIDs`에 넣는다 (DIG-006-E, #118)
- 연결 저장(#124): `Shared/Core/Domain/Archive/Sources/UseCases/LinkReleaseUseCase.swift`, 값 `Entities/ReleaseLink.swift` (DIG-006-E). 부르는 곳은 `Shared/Features/Digging/Sources/DiggingInteractor.swift`
- 크레이트에 담은 곡(#124, #110): `Shared/Core/Domain/Search/Sources/Entities/ReleaseLink+Catalog.swift`, `CrateTrack+Catalog.swift` (DIG-006-G)

### 주요 값 및 원문 표현식
- `찾는 값 = 제목 + 아티스트 + 앨범`. `앨범 + 첫 아티스트`로 앨범을 먼저 찾고, 같은 발매가 없으면 `제목 + 첫 아티스트`로 곡을 찾아 그 곡이 실린 발매를 본다
- `아티스트 비교 = 쉼표 앞 첫 이름`(COM-009-H와 같음), `앨범 비교 = 끝의 " - Single", " - EP"를 뗀 이름`(기록이 떼고 저장하므로)
- `iTunes 요청 한도 = 60초에 20회, 넘으면 차례가 올 때까지 기다림. 캐시 = 응답 100건, 앱을 끄면 비워짐`
- `발매 ID 키 = itunes.release`, `아티스트 ID 키 = itunes.artist`. `itunes` 키는 곡 기록에서 곡 ID라 듣기 링크([ARC-023](../ARC/ARC-023-listen-in-music-app.md))가 깨지지 않도록 쓰지 않는다

### 검증 방법
- 후보 하나, 여러 개, 없음: `FindReleaseUseCaseTests`
- 자동 연결, 후보 고르기, 저장, 다시 찾지 않음: `DiggingInteractorTests`, `ReleaseLinkTests`, 크레이트에 담는 ID: `CrateTrackCatalogTests`
- 요청 한도 초과, 네트워크 실패, 캐시: `RequestLimiterTests`, `ITunesRemoteDataSourceImplTests`, `ITunesMusicCatalogTests`

### 비고
- `발매 ID만으로는 아티스트 ID를 알 수 없다. 그래서 아티스트 ID도 기록에 같이 저장하고, 둘 중 하나라도 없으면 다시 연결한다 (#124)`
- `담는 아티스트 ID는 곡의 아티스트가 먼저다. 모음집은 발매의 아티스트가 Various Artists라서, 곡에 아티스트 ID가 없을 때만 발매의 것을 쓴다 (DIG-006-G, #110)`
- `기록에 저장하지 못해도 디깅은 이어 가고, 다음 디깅에서 다시 찾는다`

### 변경 이력
- `2026-12-25 크레이트에 담은 곡은 발매·아티스트 ID가 있으면 연결을 건너뜀(G) 확정. OQ-DIG-009 해소 (#110)`
- `2026-12-25 연결한 발매 ID를 저장할 때 아티스트 ID도 같이 저장, 근거 코드 갱신 (#124)`
- `2026-12-25 하나로 확실한 기준(아티스트·앨범 이름이 같은 발매가 하나, 대소문자·공백 무시)과 후보 없음(DIG-006-F) 확정. OQ-DIG-001 해소 (#119)`
- `2026-12-25 제정: 디깅을 처음 시작할 때 연결, 하나면 자동·여러 개면 사용자 선택, ID는 기록에 저장 (#109, #117)`
</details>
