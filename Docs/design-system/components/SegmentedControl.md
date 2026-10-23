# SegmentedControl

> 상태: 초안 · Figma: [SegmentedControl](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz?node-id=6-73) · 토큰: [tokens.json](../tokens/tokens.json)

## 목적
같은 화면 안 2~4개 보기 전환.

## 대체 대상
- ChartViewController UISegmentedControl
- ArchiveFolderView Picker(.segmented)

## 해부도
1. 시스템 세그먼트 컨트롤 (iOS 26+는 Liquid Glass)

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `content` | text | icon | icon이면 각 세그먼트에 접근성 라벨 필수 |

## 사용 토큰
- `semantic.typography.label.md`

## 접근성
- 시스템 컨트롤의 접근성 그대로.

## 관련 정책
- 없음

## 제스처
해당 없음.

## 비고
시스템 크롬이므로 외형을 커스텀하지 않는다. 이 문서는 사용 규칙(세그먼트 수, 라벨 길이, 아이콘 사용 조건)만 정한다.

## Android 매핑
Material3 SegmentedButton.
