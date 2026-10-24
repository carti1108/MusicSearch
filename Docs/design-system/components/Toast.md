# Toast

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `Toast` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSToast`, `dsToast` (MusicSearch/Core/DesignSystem/Sources/Components/Toast/DSToast.swift)

## 목적
짧은 결과 알림 (신규). 원터치 보관 피드백·넛지(ARC-016)에 쓴다.

## 대체 대상
- 없음 (현재 앱에 토스트 없음)

## 해부도
1. GlassContainer 표면 (medium)
2. 아이콘
3. 메시지 (최대 2줄)
4. 액션 버튼 (선택, 예: "실행 취소")

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `kind` | info | success | error | success = status.success 아이콘, error = status.error 아이콘 |
| `action` | false | true |  |

## 사용 토큰
- `semantic.color.text.primary`
- `semantic.color.status.success`
- `semantic.color.status.error`
- `semantic.typography.body.sm`
- `semantic.typography.label.md`
- `semantic.space.sm`
- `semantic.space.md`
- `semantic.radius.xl`
- `semantic.color.card.weak.fill`
- `semantic.color.card.weak.stroke`
- `semantic.color.card.medium.fill`
- `semantic.color.card.medium.stroke`
- `semantic.color.card.shadow`
- `semantic.effect.card.weak.blur`
- `semantic.effect.card.medium.blur`
- `semantic.effect.card.shadow.radius`
- `semantic.effect.card.shadow.y`

## 접근성
- 나타날 때 VoiceOver 공지.
- 액션이 있으면 사라지기 전 충분한 시간 (노출 시간은 컴포넌트 구현 계획에서 정함).

## 관련 정책
- ARC-016 (보관 피드백·넛지 문구는 정책 기준)

## 제스처
해당 없음.

## Android 매핑
Snackbar를 토큰으로 스타일링.
