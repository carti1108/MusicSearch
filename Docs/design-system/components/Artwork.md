# Artwork

> 상태: 초안 · Figma: [MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) › Components › `Artwork` · 토큰: [tokens.json](../tokens/tokens.json)
> 구현: `DSArtwork` (MusicSearch/Core/DesignSystem/Sources/Components/Artwork/DSArtwork.swift)

## 목적
앨범아트 이미지 하나. 원격 URL·로컬 데이터·플레이스홀더를 같은 모양으로 그린다.

## 대체 대상
- Core/Util/UIImageView+RemoteImage.swift 사용처 (UIKit)
- SettingsView·ArchiveTrackSearchView의 AsyncImage
- ArchiveMain·ArchiveFolderDetail의 UIImage(data:) 커버

## 해부도
1. 이미지 또는 플레이스홀더 (음표 아이콘 + surface.raised 배경)
2. 모서리 클립

## 변형·상태

| 속성 (Figma 변형 속성) | 값 | 비고 |
|---|---|---|
| `size` | compact | regular | large | compact 48pt, regular 56pt, large = 부모 너비 |
| `content` | image | placeholder | 로딩 중·실패 시 placeholder |

## 사용 토큰
- `semantic.size.artwork.compact`
- `semantic.size.artwork.regular`
- `semantic.radius.md`
- `semantic.color.surface.raised`
- `semantic.color.text.secondary`

## 접근성
- 장식 이미지로 취급해 VoiceOver에서 숨긴다 (정보는 부모 행이 읽음).

## 관련 정책
- 없음

## 제스처
해당 없음.

## 비고
이미지 로딩은 프로토콜로 추상화하고 Kingfisher 구현을 주입한다. 테스트에서는 즉시 결과를 돌려주는 로더로 교체한다.

## Android 매핑
이미지 로더는 인터페이스로 주입 (iOS와 같은 원칙), 구현은 Coil.
