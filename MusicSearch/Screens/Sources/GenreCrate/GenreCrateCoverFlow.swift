import MSDesignSystem
import SharedCrateDomain
import SharedFeatureGenreCrateInterface
import SwiftUI

/// 크레이트 곡 화면: 커버 캐러셀, 가운데 곡의 흐린 배경, 아래 글래스 패널(MAP-002).
/// 미리듣기는 패널의 재생 버튼으로만 한다(COM-009-A 폐기).
struct GenreCrateCoverFlow: View {
    let tracks: [CrateTrack]
    let state: GenreCrateViewState
    let send: (GenreCrateViewAction) -> Void

    @State private var centeredID: String?
    @State private var toast: DSToastItem?
    @State private var shakes = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 1:1 커버 한 변. 제목·아티스트는 아래 패널에 둔다.
    private static let coverSide: CGFloat = 300
    private static let backdropFade: Animation = .easeInOut(duration: 0.5)

    private var current: CrateTrack? {
        tracks.first { $0.id == centeredID } ?? tracks.first
    }

    var body: some View {
        VStack(spacing: DSSpacing.lg) {
            carousel
                .modifier(ShakeEffect(shakes: CGFloat(shakes)))
                .padding(.top, DSSpacing.md)
            Spacer(minLength: DSSpacing.lg)
            if let current {
                GenreCrateControlPanel(
                    track: current,
                    isLiked: state.likedTrackIDs.contains(current.id),
                    isPlaying: state.playingTrackID == current.id,
                    time: GenreCratePreviewTime(elapsed: state.playingTrackID == current.id ? state.previewElapsed : 0),
                    previousID: tracks.crateTrackID(from: current.id, by: -1),
                    nextID: tracks.crateTrackID(from: current.id, by: 1),
                    onLike: { send(.likeTapped(id: current.id)) },
                    onMove: { centeredID = $0 },
                    onPlay: { send(.playTapped(id: current.id)) }
                )
                .padding(.horizontal, DSSpacing.lg)
                .padding(.bottom, DSSpacing.xl)
            }
        }
        .padding(.vertical, DSSpacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { backdrop }
        .animation(Self.backdropFade, value: current?.id)
        .onChange(of: centeredID) { _, id in
            if let id { send(.centeredTrackChanged(id: id)) }
        }
        .onChange(of: state.previewUnavailable) { _, notice in
            guard notice != nil else { return }
            toast = DSToastItem(message: GenreCrateViewState.previewUnavailableMessage)
            // 동작 줄이기가 켜져 있으면 흔들지 않고 토스트와 햅틱만 남긴다.
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 0.4)) { shakes += 1 }
        }
        .sensoryFeedback(.warning, trigger: state.previewUnavailable)
        .dsToast($toast)
    }

    private var carousel: some View {
        CoverCarousel(
            items: tracks,
            centeredID: $centeredID,
            cardSize: CGSize(width: Self.coverSide, height: Self.coverSide),
            card: { track in
                DSArtwork(.remote(track.crateCoverURL), size: .large(Self.coverSide))
                    .accessibilityLabel("\(track.title), \(track.artist)")
            },
            onSelect: { centeredID = $0 }
        )
        .frame(height: Self.coverSide)
    }

    private var backdrop: some View {
        ZStack {
            if let current {
                DSBlurredBackdrop(.artwork(.remote(current.crateCoverURL)), style: .glass)
                    .id(current.id)
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
    }
}

/// 미리듣기를 지원하지 않는 곡을 좌우로 흔든다(COM-009-F).
private struct ShakeEffect: GeometryEffect {
    var shakes: CGFloat
    private static let amplitude: CGFloat = 10
    private static let swingsPerShake: CGFloat = 3

    var animatableData: CGFloat {
        get { shakes }
        set { shakes = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(
            translationX: Self.amplitude * sin(shakes * .pi * 2 * Self.swingsPerShake), y: 0
        ))
    }
}

/// 커버 아래 글래스 패널: 제목·아티스트, 30초 진행 바, 컨트롤 줄(하트 · 이전 · 재생 · 다음 · 음악 앱).
/// 글래스가 배경 밝기를 따라가므로 글자·아이콘은 `.primary`/`.secondary`로 글래스를 따른다.
private struct GenreCrateControlPanel: View {
    let track: CrateTrack
    let isLiked: Bool
    let isPlaying: Bool
    let time: GenreCratePreviewTime
    let previousID: String?
    let nextID: String?
    let onLike: () -> Void
    let onMove: (String) -> Void
    let onPlay: () -> Void

    private static let iconSize: CGFloat = 24
    private static let tapTargetSide: CGFloat = 44
    private static let playButtonSide: CGFloat = 56
    private static let progressHeight: CGFloat = 4
    private static let disabledOpacity: Double = 0.3

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: DSSpacing.md) {
            VStack(spacing: DSSpacing.xxs) {
                Text(track.title)
                    .dsTypography(DSTypography.titleMd)
                Text(track.artist)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            progress
            controls
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, DSSpacing.lg)
        .padding(.vertical, DSSpacing.md)
        .modifier(PanelGlass())
        .sensoryFeedback(.selection, trigger: isLiked)
    }

    private var progress: some View {
        VStack(spacing: DSSpacing.xxs) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(.secondary.opacity(0.3))
                    Capsule().fill(.primary)
                        .frame(width: proxy.size.width * time.fraction)
                }
            }
            .frame(height: Self.progressHeight)
            HStack {
                Text(time.elapsedText)
                Spacer()
                Text(time.remainingText)
            }
            .dsTypography(DSTypography.monoSm)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("미리듣기 \(time.elapsedText), 남은 시간 \(time.remainingText)")
    }

    private var controls: some View {
        HStack {
            iconButton(isLiked ? .heartFill : .heart, label: isLiked ? "아카이브에서 빼기" : "아카이브에 담기", action: onLike)
            Spacer()
            moveButton(.previous, to: previousID, label: "이전 곡")
            Spacer()
            playButton
            Spacer()
            moveButton(.next, to: nextID, label: "다음 곡")
            Spacer()
            iconButton(.openExternal, label: "음악 앱에서 열기") {
                if let url = track.crateExternalURL { openURL(url) }
            }
            .disabled(track.crateExternalURL == nil)
            .opacity(track.crateExternalURL == nil ? Self.disabledOpacity : 1)
        }
    }

    private var playButton: some View {
        Button(action: onPlay) {
            (isPlaying ? DSIcon.pause : DSIcon.play).image
                .font(.system(size: Self.iconSize))
                .foregroundStyle(DSColor.backgroundBase.color)
                .frame(width: Self.playButtonSide, height: Self.playButtonSide)
                .background(DSColor.textPrimary.color, in: Circle())
                .environment(\.colorScheme, .light)
        }
        .buttonStyle(DSPressStyle())
        .accessibilityLabel(isPlaying ? "정지" : "30초 듣기")
    }

    private func moveButton(_ icon: DSIcon, to id: String?, label: String) -> some View {
        iconButton(icon, label: label) { if let id { onMove(id) } }
            .disabled(id == nil)
            .opacity(id == nil ? Self.disabledOpacity : 1)
    }

    private func iconButton(_ icon: DSIcon, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            icon.image
                .font(.system(size: Self.iconSize))
                .frame(width: Self.tapTargetSide, height: Self.tapTargetSide)
        }
        .buttonStyle(DSPressStyle())
        .accessibilityLabel(label)
    }
}

/// 패널용 둥근 사각 글래스. DS 글래스(`dsGlassBackground`)는 캡슐뿐이다.
private struct PanelGlass: ViewModifier {
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: DSRadius.xl, style: .continuous)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.ultraThinMaterial, in: shape)
        }
    }
}
