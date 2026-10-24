# BlurredBackdrop

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `BlurredBackdrop` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSBlurredBackdrop` (MusicSearch/Core/DesignSystem/Sources/Components/Backdrop/DSBlurredBackdrop.swift)

## 목적
화면 전체 배경. 대표 곡 앨범아트를 크게 키워 흐리게 깔거나, 날씨 그라데이션을 깐다.

## 대체 대상
- Chart·MusicDigging의 Kingfisher 흐림 이미지 배경 (블러·오버레이 0.2/0.4 제각각)
- WeatherRecommendationViewController의 리터럴 그라데이션 5종 (`gradientColors(for:)`)
- ArchiveView·ArchiveSearchView의 흐림 원 배경

## 해부도
1. 소스: 대표 곡 아트 (Chart = 1위 곡, Digging = 시드 곡) / 날씨 그라데이션 / 어두운 흐림
2. 블러
3. 어둡게 덮는 오버레이 (검정 35%, 날씨는 없음)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `source` | image | weather | dark | weather는 날씨 상태별 `color.weather.<상태>.top/bottom` |

## 사용 토큰
- `semantic.color.background.base`
- `semantic.color.weather.clear.top`
- `semantic.color.weather.clear.bottom`
- `semantic.color.weather.clouds.top`
- `semantic.color.weather.clouds.bottom`
- `semantic.color.weather.rain.top`
- `semantic.color.weather.rain.bottom`
- `semantic.color.weather.thunderstorm.top`
- `semantic.color.weather.thunderstorm.bottom`
- `semantic.color.weather.snow.top`
- `semantic.color.weather.snow.bottom`

## 접근성
- 장식, VoiceOver에서 숨김.
- "동작 줄이기"·"투명도 줄이기" 설정 시 단색 background.base로 대체.

## 관련 정책
- 없음

## 제스처
해당 없음.

## Android 매핑
API 31+ RenderEffect 블러, 미만은 단색.
