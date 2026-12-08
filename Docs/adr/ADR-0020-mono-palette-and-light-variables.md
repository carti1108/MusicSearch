# [ADR-0020] 흑백 팔레트와 라이트 모드를 Figma `light/` 변수로 관리

| 상태 | 결정일 | 대상 모듈 | 관련 정책 |
| :---: | :---: | :---: | :---: |
| `승인` | 2026-12-08 | `Docs/design-system`, `Tools/design-tokens`, `Tools/figma-builder`, `MSDesignSystem` | 해당 없음 (서비스 정책 변경 없음) |

---

## 1. 배경

- 앱을 다크 전용에서 라이트·다크를 모두 지원하는 흑백 테마로 바꿨다. 포인트 색도 무채색이고, 컬러는 앨범 아트·블러 배경·상태 색에만 남긴다.
- [ADR-0008](./ADR-0008-figma-ssot-and-token-codegen.md)은 Figma 변수를 모드 `dark` 하나로 두고, 플러그인이 변수 값을 덮어쓰지 않는다고 정했다.
- Figma Starter 요금제는 변수 컬렉션마다 모드를 1개만 허용한다. `light` 모드를 추가할 수 없다.
- 라이트 값이 코드의 손 매핑(`DSColorToken+Light.swift`)에만 있어 Figma → `tokens.json` → Swift 흐름 밖에 있었다.

## 2. 결정

1. 라이트 값은 같은 `semantic` 컬렉션의 `light/color/...` 변수로 둔다. 다크 `color/...`와 이름이 같고 접두어만 다르다. `tokens.json`에서는 `semantic.light.color.*`다.
2. 생성기는 `color.X`와 `light.color.X`를 짝지어 `DSColorToken(dark:light:)`를 만든다. 한쪽이 없으면 실패한다. 화면 모드에 맞는 값은 iOS가 그릴 때 고른다.
3. 색 값의 기준은 `Tools/figma-builder/code.js`의 색 표(`PRIMITIVE_ADDITIONS`, `SEMANTIC_COLORS`)다. 플러그인은 실행할 때마다 다크·라이트 색 변수 값을 이 표대로 덮어쓴다. ADR-0008의 "변수 값은 플러그인이 덮어쓰지 않는다"를 대체한다.
4. 필수 토큰과 글자 대비(WCAG AA 4.5:1) 검사는 라이트 값에도 같이 적용한다.
5. 플러그인은 Components·Screens·Tokens 견본을 다크·라이트 두 벌로 그린다.

## 3. 고려한 대안과 기각 사유

| 대안 | 장점 | 기각 사유 |
| :--- | :--- | :--- |
| **A. `semantic` 컬렉션에 `light` 모드 추가** | Figma 표준 방식, 프레임 단위 모드 전환 | Starter 요금제에서 불가 (모드 1개) |
| **B. 별도 컬렉션 `semantic-light`** | 모드 제한 회피 | Tokens Studio가 세트를 하나 더 내보내 가져오기·참조 처리를 바꿔야 하고, 컬렉션 간 이름 중복 처리가 필요 |
| **C. 라이트 값은 `tokens.json`에만** | 작업량 적음 | Figma가 원본이라는 ADR-0008 원칙이 깨지고 Figma에서 라이트를 볼 수 없음 |
| **D. 같은 컬렉션에 `light/` 변수 (채택)** | 가져오기 코드 변경 없음, Figma에서 다크·라이트를 나란히 봄, 생성기가 짝 누락을 잡음 | — |

## 4. 트레이드오프

| 구분 | 내용 |
| :--- | :--- |
| **얻는 것** | 라이트 값도 Figma → `tokens.json` → Swift 흐름을 타고, 대비 검사를 받는다 |
| **감수하는 것** | Figma에서 직접 고친 색 값은 다음 플러그인 실행 때 표 값으로 돌아간다. 색은 `code.js` 표에서 고친다 |
| **감수하는 것** | 색 변수가 두 배가 되고, Figma에서 프레임 단위로 모드를 바꿔 볼 수 없어 컴포넌트·화면을 두 벌 그린다 |
| **감수하는 것** | 유료 요금제로 바꾸면 `light` 모드로 옮기는 작업이 따로 필요하다 |
