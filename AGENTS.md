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
- 서비스 정책의 유일한 근거는 `Docs/policies/`다. 정책에 관한 질문에는 이 폴더만 근거로 답하고, 정책 번호(예: ARC-001)를 함께 밝힌다.
- `Docs/policies/`에 없는 정책을 코드에서 추측해 "정책"이라고 답하지 않는다. 없으면 없다고 말하고 추가할지 묻는다.
- 정책 추가·수정·폐기·점검은 `policy-manager` 스킬 절차를 따른다. (`.agents/skills/policy-manager/SKILL.md`)
- 코드를 바꿀 때 정책에 영향이 있으면, 먼저 해당 정책을 확인하고 정책과 코드가 함께 바뀌도록 한다.
- 코드와 정책이 다르면 정책을 기준으로 보고, 어느 쪽이 맞는지 사용자에게 확인한다.

---

## 3. 저장소 구조 (모노레포)

```text
MusicSearch/            # 저장소 루트
├── MusicSearch/        # iOS 앱 소스 (Tuist 모듈)
├── Tuist/, Workspace.swift
├── Back/               # 백엔드 (Kotlin/Spring Boot, Gradle). 자체 CLAUDE.md 있음
└── Docs/               # 정책(SSOT)·ADR·가이드. 서브모듈 아님, 같은 저장소의 일반 폴더
```

- iOS 빌드·테스트는 맥에서만 한다. `Docs/`와 `Back/` 편집은 어느 기기에서든 가능하다.
- 기기를 바꾸기 전에는 작업 브랜치를 commit·push하고, 이동한 기기에서 `git pull --rebase`로 시작한다.
- 백엔드 명령은 `Back/`에서 실행한다 (`./gradlew test`).

---

## 4. 빌드·테스트

```bash
tuist generate   # 프로젝트/워크스페이스 생성
tuist test       # 전체 테스트 실행
```

개별 모듈만 테스트하려면 `tuist test <SchemeName>` (예: `tuist test Archive`).

**빌드·테스트는 사용자가 직접 실행한다.** AI 에이전트는 `tuist build`/`test`/`run`, `xcodebuild`, `swift build`/`test`를 실행하지 않는다 (`.claude/settings.json`에서 차단). 검증이 필요한 단계에서는 실행할 명령과 기대 결과를 알려 주고 멈춘 뒤, 사용자가 붙여 준 결과로 다음 단계를 판단한다. TDD의 "실패 확인"도 같은 방식으로 사용자에게 요청한다. `tuist generate`와 Node 도구(`Tools/design-tokens`의 `npm test` 등)는 실행해도 된다.
