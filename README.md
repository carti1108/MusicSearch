# MusicSearch-Docs

MusicSearch 프로젝트(iOS 클라이언트 및 백엔드)의 서비스 정책(SSOT), 아키텍처 가이드 및 기술 문서를 통합 관리하는 중앙 저장소입니다.

`MusicSearch`(iOS)와 `MusicSearch-Back`(백엔드) 양쪽 프로젝트에서 **Git Submodule**로 참조합니다.

---

## 📂 문서 저장소 구조

```text
MusicSearch-Docs/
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
│   └── COM/               # 🛠️ 전역 공통 (Common) 정책 가이드 & 상세 7건
├── adr/                   # 🧭 아키텍처 결정 기록 (ADR: 왜 이 기술/구조를 선택했는가)
│   ├── ADR-0001-bff-and-redis-cache.md  # BFF 서버 및 Redis 캐시 계층 채택
│   └── ADR-0002-ports-and-adapters-multi-module.md  # 포트-어댑터 구조 및 Gradle 멀티모듈 채택
├── RIBs-Guide.md          # 📐 iOS RIBs 아키텍처 구현 및 라우팅 가이드
└── README.md              # 저장소 개요 및 서브모듈 동기화 가이드
```

---

## 📖 문서 탐색 가이드 (사람을 위한 3단계 탐색)

1. **전체 조망**: [policies/README.md](./policies/README.md)에서 전체 서비스 도메인 맵과 영역별 요약을 확인합니다.
2. **도메인 허브**: 알고 싶은 기능 폴더의 `README.md`(예: [ARC 가이드](./policies/ARC/README.md), [SRC 가이드](./policies/SRC/README.md))를 열어 **사용자 흐름도(Mermaid)**와 **정책 한눈에 보기 표(Policy Matrix)**를 확인합니다.
3. **원자적 상세 스펙**: 엣지 케이스, 구체적 수치, 에러 문구 및 구현 근거 코드가 필요할 때 개별 정책 문서([ARC-001](./policies/ARC/ARC-001-new-track-input-validation.md) 등)를 참조합니다.
4. **미해결 과제**: 기획 논의 중이거나 수정 예정인 버그는 [open-questions.md](./policies/open-questions.md)에서 확인합니다.
5. **설계 배경(ADR)**: 정책이 "무엇을" 정했는지가 아니라 "왜 그 기술·구조를 골랐는지"가 궁금하면 [adr/](./adr/ADR-0001-bff-and-redis-cache.md)를 참조합니다.

---

## 🔄 서브모듈 동기화 가이드

### 1. 최신 정책 가져오기 (Pull)
각 프로젝트(`MusicSearch` 또는 `MusicSearch-Back`) 루트에서 아래 명령어로 최신 정책을 동기화합니다:

```bash
git submodule update --remote
```

### 2. 정책 수정 및 배포 (Push)
어느 프로젝트에서든 서브모듈 폴더 내부에서 문서를 수정한 후 커밋/푸시하면 원격 저장소에 반영됩니다:

```bash
cd Docs  # 또는 cd docs (백엔드)
git add .
git commit -m "docs: 정책 변경 내용 요약"
git push origin main
```
