# BlurredBackdrop

> 상태: 초안 · Figma: [BlurredBackdrop](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz?node-id=7-46) · 토큰: [tokens.json](../tokens/tokens.json)

## 목적
화면 전체 배경 장식.

## 대체 대상
- ArchiveView·ArchiveSearchView의 흐림 원 배경 (크기·오프셋 제각각)
- Chart·MusicDigging의 Kingfisher 흐림 이미지 배경 (블러 스타일·오버레이 0.2/0.4 제각각)

## 해부도
1. 소스 (이미지 또는 그라데이션)
2. 블러
3. 어둡게 덮는 오버레이 (background.base 기반)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `source` | image | gradient | image = 대표 앨범아트, gradient = 이미지 없는 화면 |

## 사용 토큰
- `semantic.color.background.base`
- `semantic.effect.card.medium.blur`

## 접근성
- 장식, VoiceOver에서 숨김.
- "동작 줄이기"·"투명도 줄이기" 설정 시 단색 background.base로 대체.

## 관련 정책
- 없음

## 제스처
해당 없음.

## Android 매핑
API 31+ RenderEffect 블러, 미만은 단색.
