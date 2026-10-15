# MusicSearch-Docs

MusicSearch 프로젝트(iOS 클라이언트 및 백엔드)의 서비스 정책(SSOT), 아키텍처 가이드 및 기술 문서를 통합 관리하는 중앙 저장소입니다.

`MusicSearch`(iOS)와 `MusicSearch-Back`(백엔드) 양쪽 프로젝트에서 **Git Submodule**로 참조합니다.

---

## 📂 디렉터리 구조

```text
MusicSearch-Docs/
├── policies/              # 서비스 비즈니스 및 공통 기술 정책 (SSOT)
│   ├── README.md          # 정책 전체 목차 및 개요
│   ├── CHANGELOG.md       # 정책 변경 이력
│   ├── open-questions.md  # 정책 미해결 과제 및 검토 안건 (Open Questions)
│   ├── WTR/               # 날씨 기반 추천 (WeatherRecommendation) 정책
│   ├── ARC/               # 보관함 (Archive) 정책
│   ├── CHT/               # 차트 (Chart) 정책
│   ├── SRC/               # 검색 (TrackSearch) 정책
│   ├── DIG/               # 음악 디깅 (MusicDigging) 정책
│   ├── SET/               # 설정 (Settings) 정책
│   └── COM/               # 전역 공통 (Common) 정책
├── RIBs-Guide.md          # iOS RIBs 아키텍처 구현 및 라우팅 가이드
└── README.md              # 문서 저장소 개요 및 서브모듈 동기화 가이드
```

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