# Docs

MusicSearch 프로젝트(iOS 클라이언트 및 백엔드)의 서비스 정책(SSOT), 아키텍처 가이드 및 기술 문서를 통합 관리하는 중앙 폴더입니다.

`MusicSearch` 모노레포의 `Docs/` 폴더이며, iOS(`MusicSearch/`)와 백엔드(`Back/`)가 함께 참조합니다.

---

## 📂 문서 저장소 구조

```text
Docs/
├── policies/              # 서비스 비즈니스 및 공통 기술 정책 (SSOT)
│   ├── README.md          # 🌟 정책 전체 대시보드 및 도메인 맵
│   ├── CHANGELOG.md       # 정책 변경 이력
│   ├── open-questions.md  # ⚠️ 기획 검토 및 미해결 안건 목록
│   ├── ARC/               # 📦 보관함 (Archive) 정책 가이드 & 상세 15건
│   ├── SRC/               # 🔍 트랙 검색 (TrackSearch) 정책 가이드 & 상세 12건
│   ├── CHT/               # 📊 음원 차트 (Chart) 정책 가이드 & 상세 12건
│   ├── WTR/               # 🌦️ 날씨 추천 (Weather) 정책 가이드 & 상세 11건
│   ├── DIG/               # 🎵 음악 디깅 (MusicDigging) 정책 가이드 & 상세 2건
│   ├── SET/               # ⚙️ 설정 (Settings) 정책 가이드 & 상세 1건
│   └── COM/               # 🛠️ 전역 공통 (Common) 정책 가이드 & 상세 8건
├── adr/                   # 🧭 아키텍처 결정 기록 (ADR: 왜 이 기술/구조를 선택했는가)
│   ├── ADR-0001-bff-and-redis-cache.md  # BFF 서버 및 Redis 캐시 계층 채택
│   ├── ADR-0002-ports-and-adapters-multi-module.md  # 포트-어댑터 구조 및 Gradle 멀티모듈 채택
│   ├── ADR-0003-custom-recommendation-engine.md  # 자체 추천 엔진 및 로컬 백엔드/Gemini AI 채택
│   ├── ADR-0004-global-audio-preview-and-itunes-search-api.md  # iTunes Search API 기반 미리듣기
│   ├── ADR-0005-custom-tags-and-no-collision-bookmark.md  # 커스텀 태그 및 무충돌 원터치 보관
│   ├── ADR-0006-local-first-archive-sync.md  # Local-First 보관함 동기화
│   ├── ADR-0007-monorepo-consolidation.md  # 단일 모노레포 통합
│   └── ADR-0008-figma-ssot-and-token-codegen.md  # Figma SSOT 토큰 파이프라인
├── design-system/         # 🎨 플랫폼 중립 디자인 시스템 명세 (Figma SSOT, 토큰·컴포넌트)
│   ├── README.md          # 흐름, 이름 규칙, 명령, 컴포넌트 목록
│   ├── tokens/tokens.json # 디자인 토큰 (DTCG)
│   └── components/        # 컴포넌트별 명세 16건
├── RIBs-Guide.md          # 📐 iOS RIBs 아키텍처 구현 및 라우팅 가이드
└── README.md              # 문서 개요
```

---

## 📖 문서 탐색 가이드 (사람을 위한 3단계 탐색)

1. **전체 조망**: [policies/README.md](./policies/README.md)에서 전체 서비스 도메인 맵과 영역별 요약을 확인합니다.
2. **도메인 허브**: 알고 싶은 기능 폴더의 `README.md`(예: [ARC 가이드](./policies/ARC/README.md), [SRC 가이드](./policies/SRC/README.md))를 열어 **사용자 흐름도(Mermaid)**와 **정책 한눈에 보기 표(Policy Matrix)**를 확인합니다.
3. **원자적 상세 스펙**: 엣지 케이스, 구체적 수치, 에러 문구 및 구현 근거 코드가 필요할 때 개별 정책 문서([ARC-001](./policies/ARC/ARC-001-new-track-input-validation.md) 등)를 참조합니다.
4. **미해결 과제**: 기획 논의 중이거나 수정 예정인 버그는 [open-questions.md](./policies/open-questions.md)에서 확인합니다.
5. **설계 배경(ADR)**: 정책이 "무엇을" 정했는지가 아니라 "왜 그 기술·구조를 골랐는지"가 궁금하면 [adr/](./adr/ADR-0001-bff-and-redis-cache.md)를 참조합니다.

---
