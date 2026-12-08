# [ADR-0008] Figma를 디자인 SSOT로 하는 토큰 파이프라인(DTCG JSON + Style Dictionary) 채택

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `부분 대체됨 (→ ADR-0020, 모드·변수 덮어쓰기)` | 2026-10-24 | `Docs/design-system`, `Tools/design-tokens`, `Tools/figma-builder`, `MSDesignSystem` (iOS), 후속 Android | 해당 없음 (서비스 정책 변경 없음) |

---

## 1. 배경

- 같은 앱을 iOS·Android 네이티브로 각각 구현하기로 했고, 두 앱이 하나의 디자인 시스템 명세를 공유해야 한다.
- 현재 iOS의 디자인 값은 `DesignSystem.swift` 한 파일과 각 화면의 리터럴(폰트 약 39곳, 색 약 48곳, 모서리 약 22곳)에 흩어져 있고, 같은 패턴이 화면마다 다르게 그려진다 ([설계 문서](../superpowers/specs/2026-10-23-design-system-design.md) §2).
- 이 프로젝트로 보여 주려는 역량이 "디자인 명세와 Figma를 읽고 구현한다"이므로(설계 문서 §1), 실무처럼 Figma에서 코드로 이어지는 흐름이 필요하다.

## 2. 결정

1. Figma 변수(컬렉션 `primitive`·`semantic`, 모드 `dark`)와 컴포넌트를 디자인 **SSOT**로 삼는다.
2. Figma 변수는 **Tokens Studio 플러그인**(W3C DTCG 형식)으로 내보내고, `npm run import`가 정규화·검증해 `Docs/design-system/tokens/tokens.json`에 기록한다. 이 파일은 손으로 고치지 않는다.
3. `tokens.json`에서 **Style Dictionary**로 플랫폼 코드를 생성한다 (iOS `DesignTokens.swift`, 후속 Android Kotlin). 생성물은 커밋해 빌드에 Node가 필요 없게 한다.
4. 필수 토큰·참조·글자 대비(WCAG AA 4.5:1)·생성물과 커밋본 일치를 `npm test`·`validate`·`check`로 검사한다.
5. Figma 초안(Components·Screens 페이지)은 **Figma 개발 플러그인**(`Tools/figma-builder`)으로 생성하고, 디자인 피드백은 플러그인 코드에 반영한다.

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **A. JSON을 SSOT로** (Figma는 JSON의 시각화) | Figma·코드 작업 병행, 도구 의존 적음 | 디자인 수정이 JSON 편집에서 시작돼 "Figma를 읽고 구현"하는 흐름이 사라지고, Figma가 낡기 쉬움 |
| **B. 코드(Swift)를 SSOT로** | 현 구조 유지 | Android가 Swift를 기준으로 삼을 수 없음. 플랫폼 중립 명세 부재 |
| **C. Figma Dev Mode를 보고 수동 전사** | 도구 추가 없음 | 값 불일치를 잡을 장치가 없음 (설계 문서의 실패 기준 "명세·Figma·코드가 다른 값") |
| **D. Figma MCP 커넥터로 변수 읽기·Figma 편집** | 사람 손이 가지 않음 | Starter 요금제 MCP 호출이 월 20회라 반복 흐름을 유지할 수 없음 (첫 초안 작성 중 한도 소진) |
| **E. Figma SSOT + Tokens Studio + Style Dictionary + 생성 플러그인 (채택)** | 실무와 같은 흐름, 반복 가능(같은 입력 → 같은 JSON), 두 플랫폼이 같은 JSON에서 생성, MCP 한도와 무관 | — |

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 값이 한 곳에서만 바뀌고 iOS·Android가 같은 값을 쓴다. 변수 이름 변경·삭제, 대비 부족, 생성물 불일치를 테스트가 잡는다 |
| **감수하는 것** | Figma를 바꿀 때마다 플러그인 내보내기 → `import` → `build`를 수동 실행해야 한다 |
| **감수하는 것** | Tokens Studio(외부 플러그인)의 내보내기 형식에 의존한다. 형식이 바뀌면 `Tools/design-tokens/src/import.js`를 고쳐야 한다 |
| **감수하는 것** | SF Pro·SF Mono는 공유 Figma 파일에서 렌더링되지 않아 미리보기는 Inter·Roboto Mono로 대체한다. `fontFamily` 토큰은 플랫폼 시스템 폰트를 뜻하며 텍스트 스타일에 바인딩하지 않는다 |
| **감수하는 것** | Figma의 `Components`·`Screens` 페이지는 플러그인 소유라 Figma에서 직접 고친 내용은 다음 실행 때 사라진다. 변수 값은 플러그인이 덮어쓰지 않는다 |
| **감수하는 것** | Node 도구(`Tools/design-tokens`)가 저장소에 추가된다. 토큰을 바꿀 때만 필요하다 |

## 5. 흐름

```mermaid
flowchart LR
    P["Tools/figma-builder<br/>(초안 생성)"] --> F["Figma 변수·컴포넌트<br/>(SSOT)"]
    F -->|Tokens Studio 내보내기| E["DTCG 내보내기 폴더"]
    E -->|npm run import<br/>정규화 + 검증| J["tokens.json"]
    J -->|npm run build| S["DesignTokens.swift"]
    J -.->|후속| K["Kotlin 토큰"]
    J -->|npm run check| C{"생성물 = 커밋본?"}
```
