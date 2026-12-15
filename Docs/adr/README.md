# 🧭 아키텍처 결정 기록 (ADR - Architecture Decision Records)

MusicSearch 프로젝트(iOS 클라이언트 및 백엔드)의 핵심 아키텍처, 프레임워크, 외부 서비스 연동 및 주요 기술 의사결정을 기록하는 지식베이스입니다.

---

## 1. 작성 및 운영 규칙 (`adr-manager` 표준)

1. **불변성 원칙 (Immutability)**:
   - ADR은 한 번 승인/채택되면 **과거 내용을 임의로 수정하거나 덮어쓰지 않습니다.**
   - 아키텍처나 기술 스택이 변경될 경우, **새로운 번호의 ADR을 작성**하고 이전 ADR의 상태를 `대체됨 (→ ADR-00xx)`으로 갱신합니다.
2. **대안 검토 필수 (Alternatives Considered)**:
   - "고려했던 대안과 기각 사유"가 명시되지 않은 결정은 ADR로 인정되지 않습니다. "왜 이것을 선택했는가"뿐만 아니라 **"왜 다른 대안을 배제했는가"**를 반드시 증명해야 합니다.
3. **트레이드오프 명시 (Trade-offs)**:
   - 모든 기술적 결정은 장점(얻는 것)과 함께 반드시 **비용·제약·한계점(감수하는 것)**을 균형 있게 기록합니다.
4. **번호 체계 및 단일 파일 원칙**:
   - 번호는 영역 구분 없는 프로젝트 전체 4자리 순번(`ADR-0001`, `ADR-0002`...)을 부여하며 재사용하지 않습니다.
   - 1개의 결정당 1개의 독립된 마크다운 파일을 유지합니다.

---

## 2. ADR 전체 목록 (Decision Index)

| 번호 | 결정 제목 | 상태 | 결정일 | 대상 모듈 | 관련 정책 (SSOT) | 파일 링크 |
| :---: | :--- | :---: | :---: | :--- | :--- | :---: |
| **ADR-0001** | BFF 서버 및 Redis 캐시 계층 채택 | `대체됨 (→ ADR-0017, 캐시 부분)` | 2026-10-16 | `MusicSearch-Back`, `MusicSearch` | [WTR-005](../policies/WTR/WTR-005-track-fetch-and-metadata-enrichment.md), [WTR-006](../policies/WTR/WTR-006-cache-policy-and-no-auto-refresh.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md) | [상세보기](./ADR-0001-bff-and-redis-cache.md) |
| **ADR-0002** | 포트-어댑터 구조 및 Gradle 멀티모듈 채택 | `승인` | 2026-10-17 | `MusicSearch-Back` | [WTR-003](../policies/WTR/WTR-003-weather-condition-and-temperature.md), [WTR-010](../policies/WTR/WTR-010-lastfm-track-normalization-and-identity.md) | [상세보기](./ADR-0002-ports-and-adapters-multi-module.md) |
| **ADR-0003** | 자체 콘텐츠 기반 추천 엔진 및 로컬 백엔드/Gemini AI 채택 | `대체됨 (→ ADR-0010)` | 2026-10-22 | 로컬 백엔드(FastAPI), `MusicSearch` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [ARC-017](../policies/ARC/ARC-017-custom-tagging-system.md) | [상세보기](./ADR-0003-custom-recommendation-engine.md) |
| **ADR-0004** | iTunes Search API 기반 인앱 오디오 미리듣기 및 롱프레스(Peek & Play) UX 채택 | `승인` | 2026-10-22 | `MusicSearch` (iOS 전역) | [COM-009](../policies/COM/COM-009-global-audio-preview.md), [ARC-016](../policies/ARC/ARC-016-no-collision-one-touch-bookmark.md) | [상세보기](./ADR-0004-global-audio-preview-and-itunes-search-api.md) |
| **ADR-0005** | 자유 커스텀 태깅 기반 보관함 고도화 및 무충돌 원터치 보관(더블탭/스와이프) UX 채택 | `승인` | 2026-10-22 | `MusicSearch` (iOS 전역) | [ARC-016](../policies/ARC/ARC-016-no-collision-one-touch-bookmark.md), [ARC-017](../policies/ARC/ARC-017-custom-tagging-system.md), [COM-009](../policies/COM/COM-009-global-audio-preview.md) | [상세보기](./ADR-0005-custom-tags-and-no-collision-bookmark.md) |
| **ADR-0006** | Local-First 보관함 동기화 및 오프라인-온라인 일관성 보장 | `승인` | 2026-10-22 | `MusicSearch`, `MusicSearch-Back` | [ARC-018](../policies/ARC/ARC-018-archive-client-server-sync.md), [REC-001](../policies/REC/REC-001-recommendation-engine.md) | [상세보기](./ADR-0006-local-first-archive-sync.md) |
| **ADR-0007** | iOS·Backend·Docs 3개 저장소를 단일 모노레포로 통합 | `승인` | 2026-10-22 | 저장소 전체 | 해당 없음 | [상세보기](./ADR-0007-monorepo-consolidation.md) |
| **ADR-0008** | Figma를 디자인 SSOT로 하는 토큰 파이프라인(DTCG JSON + Style Dictionary) 채택 | `부분 대체됨 (→ ADR-0020, 모드·변수 덮어쓰기)` | 2026-10-24 | `Docs/design-system`, `Tools/design-tokens`, `Tools/figma-builder`, `MSDesignSystem` | 해당 없음 | [상세보기](./ADR-0008-figma-ssot-and-token-codegen.md) |
| **ADR-0009** | 시스템 크롬은 플랫폼 기본을 따르고 콘텐츠 컴포넌트와 토큰만 공유 | `승인` | 2026-10-25 | `MSDesignSystem`, `MusicSearch`, Android(후속), `Docs/design-system` | [SRC-009](../policies/SRC/SRC-009-search-ui-texts-and-errors.md) | [상세보기](./ADR-0009-system-chrome-platform-native.md) |
| **ADR-0010** | 백엔드(Kotlin) 내장 곡 메타데이터 추천 엔진, Last.fm 제거 (수집·장르 출처는 ADR-0012로 갱신) | `승인` | 2026-10-25 | `Back` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [WTR-004](../policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md), [WTR-010](../policies/WTR/WTR-010-lastfm-track-normalization-and-identity.md), [DIG-001](../policies/DIG/DIG-001-seed-based-recursive-digging.md) | [상세보기](./ADR-0010-in-backend-metadata-recommendation-engine.md) |
| **ADR-0011** | 카탈로그 초기 구축을 Discogs 덤프 일괄 적재로 (시드 아티스트 기준, 교체 가능한 원본·선택 기준·저장소) | `대체됨 (→ ADR-0012)` | 2026-10-26 | `Back` | [REC-001](../policies/REC/REC-001-recommendation-engine.md) | [상세보기](./ADR-0011-discogs-dump-catalog-import.md) |
| **ADR-0012** | 카탈로그를 iTunes 스토어별 수집과 직접 만든 음악 사전(장르·사운드 결·가수 연결망)으로, Discogs·MusicBrainz 제거 | `부분 대체됨 (→ ADR-0021, 장르 사전 출처)` | 2026-10-27 | `Back` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [WTR-004](../policies/WTR/WTR-004-weather-to-mood-tag-random-mapping.md) | [상세보기](./ADR-0012-itunes-catalog-and-curated-music-dictionary.md) |
| **ADR-0013** | 고른 음악 앱 기준 링크와 교체 가능한 이미지 출처 (이미지는 선택 값, 못 찾은 곡도 응답) | `승인` | 2026-10-27 | `Back`, iOS | [SET-002](../policies/SET/SET-002-music-app-selection.md), [WTR-011](../policies/WTR/WTR-011-spotify-metadata-enrichment.md), [WTR-005](../policies/WTR/WTR-005-track-fetch-and-metadata-enrichment.md), [WTR-006](../policies/WTR/WTR-006-cache-policy-and-no-auto-refresh.md) | [상세보기](./ADR-0013-music-app-links-and-optional-artwork.md) |
| **ADR-0014** | 아카이브 중심·무드 제거·순수 다계층 장르 그래프 및 2D 공간 맵 채택 | `부분 대체됨 (→ ADR-0023 2D 좌표 산출, ADR-0024 지도 표현)` | 2026-12-03 | `Back`, `Shared`, `iOS` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md), [MAP-002](../policies/MAP/MAP-002-subgenre-crate-listening-and-archiving.md), [ARC-015](../policies/ARC/ARC-015-predefined-genres-metadata-scope.md) | [상세보기](./ADR-0014-archive-first-pure-genre-graph-and-2d-map.md) |
| **ADR-0015** | 곡·앨범 연결 아카이브 모델 및 0원 2단 재생 전략(iTunes 30초 + 외부 앱) | `승인` | 2026-12-03 | `Shared/Core`, `Features/Archive`, `Core/Audio` | [ARC-019](../policies/ARC/ARC-019-album-track-archive-and-anchor.md), [COM-009](../policies/COM/COM-009-global-audio-preview.md), [SET-002](../policies/SET/SET-002-music-app-selection.md), [MAP-002](../policies/MAP/MAP-002-subgenre-crate-listening-and-archiving.md) | [상세보기](./ADR-0015-album-track-archive-and-zero-cost-playback.md) |
| **ADR-0016** | `carti-RIBs-Swift` 기반 크로스플랫폼 공유 스택 전환(SwiftUI·UIKit 혼용) 및 `Back/` 슬림화 | `승인` | 2026-12-03 | `Shared`, `iOS`, `Web`, `Android`, `Back` | [ARC-018](../policies/ARC/ARC-018-archive-client-server-sync.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md), [REC-001](../policies/REC/REC-001-recommendation-engine.md) | [상세보기](./ADR-0016-carti-ribs-swift-multiplatform-stack-and-slim-backend.md) |
| **ADR-0017** | 응답 캐시를 Redis에서 서버 인메모리(Caffeine)로 전환 | `승인` | 2026-12-04 | `Back` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [MAP-002](../policies/MAP/MAP-002-subgenre-crate-listening-and-archiving.md) | [상세보기](./ADR-0017-in-memory-response-cache.md) |
| **ADR-0018** | 클라이언트 곡·앨범 검색을 iTunes Search API로 전환하고 Last.fm 제거 | `대체됨 (→ ADR-0025)` | 2026-12-04 | `MusicSearch` (iOS), `Shared/Data` | [ARC-010](../policies/ARC/ARC-010-search-debounce-and-query-limits.md), [COM-005](../policies/COM/COM-005-external-api-credential-hiding.md), [COM-009](../policies/COM/COM-009-global-audio-preview.md) | [상세보기](./ADR-0018-client-itunes-search-and-remove-lastfm.md) |
| **ADR-0019** | Shared 모듈 구조를 µFeature × 클린 아키텍처 계층으로 전환 | `승인` | 2026-12-06 | `Shared` | [COM-008](../policies/COM/COM-008-bff-api-error-response.md) | [상세보기](./ADR-0019-shared-microfeature-clean-architecture-layout.md) |
| **ADR-0020** | 흑백 팔레트와 라이트 모드를 Figma `light/` 변수로 관리 | `승인` | 2026-12-08 | `Docs/design-system`, `Tools/design-tokens`, `Tools/figma-builder`, `MSDesignSystem` | 해당 없음 | [상세보기](./ADR-0020-mono-palette-and-light-variables.md) |
| **ADR-0021** | 장르 사전을 MusicBrainz 장르 목록 + Wikidata 관계 + AI 보완으로 (ADR-0012 장르 출처 대체) | `부분 대체됨 (→ ADR-0022, 장르 관계 출처)` | 2026-12-12 | `Back` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [ARC-015](../policies/ARC/ARC-015-predefined-genres-metadata-scope.md), [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md) | [상세보기](./ADR-0021-genre-taxonomy-from-musicbrainz-wikidata.md) |
| **ADR-0022** | 장르 관계 출처에 MusicBrainz 덤프와 Wikipedia 정보 상자 추가 (뿌리 장르도 상위, 대분류는 속한 장르로) | `승인` | 2026-12-12 | `Back` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md) | [상세보기](./ADR-0022-genre-relations-musicbrainz-dump-and-wikipedia.md) |
| **ADR-0023** | 장르 지도 좌표를 t-SNE로, 장르 사전 생성 때 미리 계산 (ADR-0014 좌표 산출 대체) | `승인` | 2026-12-13 | `Back` | [REC-001](../policies/REC/REC-001-recommendation-engine.md), [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md) | [상세보기](./ADR-0023-genre-map-layout-tsne-precomputed.md) |
| **ADR-0024** | 장르 지도를 전체 점 그래프로 (ADR-0014 지도 표현 대체) | `승인` | 2026-12-14 | `Shared`, `iOS` | [MAP-001](../policies/MAP/MAP-001-2d-spatial-genre-map.md) | [상세보기](./ADR-0024-genre-map-full-dot-graph.md) |
| **ADR-0025** | 공개 배포 전까지 곡·앨범 검색을 백엔드 경유 Spotify로 (ADR-0018 대체) | `승인` | 2026-12-15 | `Back`, `Shared` | [ARC-010](../policies/ARC/ARC-010-search-debounce-and-query-limits.md), [COM-009](../policies/COM/COM-009-global-audio-preview.md) | [상세보기](./ADR-0025-spotify-search-via-backend-until-release.md) |

---

## 3. ADR 표준 템플릿

```markdown
# [ADR-00xx] <결정 제목>

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `제안` / `승인` / `대체됨 (→ ADR-xxxx)` / `폐기` | YYYY-MM-DD | 모듈명 | [정책ID](../policies/도메인/파일명.md) |

---

## 1. 배경
- 이 결정이 필요했던 맥락, 해결하려는 핵심 문제, 시스템적 제약사항.

## 2. 결정
- 구체적으로 무엇을 하기로 결정했는가 (구현 세부사항이 아닌 설계 및 아키텍처 방향).

## 3. 고려한 대안과 기각 사유
| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **대안 A** | ... | ... |
| **대안 B (채택)** | ... | ... |

## 4. 트레이드오프
| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 이 결정으로 얻게 되는 구체적 가치/장점 |
| **감수하는 것** | 이 결정으로 인해 발생하는 비용, 제약, 추가 관리 부담 |

## 5. 아키텍처 다이어그램 및 시퀀스 (선택)
```
