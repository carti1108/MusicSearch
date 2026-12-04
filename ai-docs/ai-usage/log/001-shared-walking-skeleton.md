# 2026-12-04 · Shared/ 공용 패키지 Walking Skeleton (#37)

> 요약: 저장소 루트에 carti-RIBs-Swift 0.3.1에 의존하는 `Shared/` SwiftPM 패키지(`SharedCore`, `SharedData`, `SharedAppRoot`)를 만들고 빈 루트 RIB을 붙였다. macOS와 Linux(Docker `swift:6.2`)에서 테스트 6건이 통과했고, macOS·Linux CI 워크플로를 추가했다.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- 이슈 #37 계획 후 승인("승인"), TDD로 구현.

## AI 산출물
- `Shared/Package.swift`: Swift 6, 비테스트 타깃마다 라이브러리 제품
- `SharedData`: `HTTPRequest`·`HTTPResponse`·`HTTPTransportError`·`HTTPTransport` (본문 `[UInt8]`, Foundation 없음). TodoModular 샘플을 따르되 Web·Android 채널(`RIBsChannel`)은 뺌
- `SharedAppRoot`: `AppRoot<Factory>`(`start(host:)`, `stop()`, `handleBackPress()`, `isRunning`), 빈 `RootInteractor`·`RootRouter`(`LaunchRouter`)
- `SharedCore`: 모듈 설명만 (모델은 #38)
- 테스트 6건: AppRoot 4건(start, stop, 시작 전 stop, 루트 뒤로가기), HTTPRequest 2건
- `.github/workflows/shared.yml`: `Shared/` 변경 시 macOS·Linux 빌드·테스트
- 루트 `README.md`에 `Shared/` 안내 한 줄, 이 `ai-docs/` 폴더

## 사람의 판단
- AI가 모듈 접두어로 `Atlas`(내부 코드명)를 제안했으나 사람이 근거를 물었고, 앱 이름을 다시 정하기로 했다. 앱 이름은 잠정 Undercurrent로 정했고, 모듈은 앱 이름과 무관한 `Shared` 접두어로 결정.
- CI 사용량 때문에 Linux 확인 필요성을 물었고, 사람이 저장소를 공개로 바꿔 macOS·Linux 잡을 모두 두기로 결정.
- AI 기록을 `Back/ai-docs`가 아닌 루트 `ai-docs/`에 두기로 결정.

## 검증
- 테스트를 먼저 쓰고 타입이 없어 컴파일이 실패하는 것을 확인(RED) 후 구현(GREEN).
- macOS `swift build && swift test`: 2개 스위트 6건 통과.
- Linux: Docker `swift:6.2`(Swift 6.2.4)에서 같은 6건 통과.
- `Shared/`에 `import Foundation` 없음.

## 검증하지 못한 것
- CI 워크플로의 GitHub 실제 실행은 PR에서 처음 확인한다.
- Windows 빌드.

## AI의 오류와 정정
- 모듈 접두어 `Atlas`를 정식 이름처럼 제안했다. 피벗 스펙 파일명에만 있는 코드명이라 근거가 약했고, `Shared`로 바꿨다.

## 근거 링크
- 이슈 #37, ADR-0016, 브랜치 `feat/shared-walking-skeleton`
