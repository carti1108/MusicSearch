# MusicSearch AI 지침 및 개발 표준

이 프로젝트는 `carti-marketplace`의 엔지니어링 표준 및 서비스 정책 체계를 기본 규칙으로 따릅니다.
모든 새 대화 및 작업 시 아래 규칙이 자동으로 적용됩니다.

---

## 1. 표준 플러그인 체계 (carti-marketplace)
- **적용 플러그인 규격**:
  - **`ios-architect`**: Tuist Micro-Features 5계층 분리 (`Interface`, `Implementation`, `Testing`, `Tests`, `Example`), Swift 6 Concurrency(Sendable, Actor 격리), RIBs & TCA 통합 아키텍처 준수.
  - **`code-reviewer`**: Google 엔지니어링 표준 및 Pn(P1~P5) 태그 기반 코드 리뷰, 동시성 안티패턴 감사.
  - **`qa-tester`**: Modern Swift Testing (`@Suite`, `@Test`, `#expect`) 표준, Given-When-Then 패턴, Mock/Spy 생성.
  - **`tech-writer`**: Mermaid 다이어그램(의존성, 레이어, 시퀀스) 및 모듈 인터페이스 명세화.
  - **`policy-manager`**: 서비스 정책 SSOT (`Docs/policies/`) 관리 및 검증.
  - **`adr-manager`**: 아키텍처/기술 결정 기록 (`Docs/adr/`).
  - **`project-docs`**: 프로젝트 문서 지도(`Docs/README.md`) 및 AI 작업 이력 기록.

---

## 2. 서비스 정책 SSOT 규칙 (중요)
- 서비스 정책의 유일한 근거는 `Docs/policies/`다. 정책 질문에는 이 폴더만 근거로 답하고, 정책 번호를 함께 밝힌다.
- 여기 없는 정책을 코드에서 임의로 추측해 "정책"이라고 답하지 않는다. 정책에 명시되지 않은 사안은 없다고 알리고 추가 여부를 묻는다.
- 코드를 변경할 때 정책에 영향이 있으면 정책과 코드가 함께 갱신되도록 한다.
- 코드와 정책 문서의 내용이 상충할 경우 정책 문서를 기준으로 보며, 어느 쪽이 맞는지 사용자에게 확인한다.
