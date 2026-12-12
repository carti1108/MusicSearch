# MusicSearch AI 지침 및 개발 표준

이 프로젝트는 `carti-marketplace`의 엔지니어링 표준 및 서비스 정책 체계를 기본 규칙으로 따릅니다.
모든 새 대화 및 작업 시 아래 규칙이 자동으로 적용됩니다.

---

## 1. 표준 플러그인 체계 (carti-marketplace)
- **적용 플러그인 규격**:
  - **`ios-architect`**: Tuist Micro-Features 5계층 분리 (`Interface`, `Implementation`, `Testing`, `Tests`, `Example`), Swift 6 Concurrency(Sendable, Actor 격리), RIBs 아키텍처 준수.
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

개별 모듈만 테스트하려면 `tuist test <SchemeName>` (예: `tuist test IOSScreens`). Shared 패키지는 `cd Shared && swift test`.

### 테스트 작성 형식
- 테스트 메서드 안을 `// given`, `// when`, `// then` 주석으로 나누고, 이름은 그 순서대로 `~했을때_~하면_~하는지`로 짓는다. `_`는 given·when·then 경계 두 곳에만 쓰고 각 부분 안의 낱말은 붙여 쓴다 (예: `검색어를입력했을때_500ms가지나면_검색해결과를그리는지`).
- 세 부분이 딱 떨어지지 않을 때만 두 마디로 쓴다. 준비할 상태가 없으면 `~하면_~하는지`(주석 `// given / when`), 동작과 확인을 가를 수 없으면 `~일때_~인지`(주석 `// when / then`).
- `@Test func 한글이름()`으로 쓰고 표시 이름 문자열과 `@Suite("…")`는 붙이지 않는다. 한 테스트에 when·then을 두 번 두지 않고 테스트를 나눈다.
