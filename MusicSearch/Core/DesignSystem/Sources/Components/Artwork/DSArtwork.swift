import SwiftUI

public enum DSArtworkSource: Sendable, Equatable {
    case remote(URL?)
    case data(Data?)
}

public enum DSArtworkSize: Sendable, Equatable {
    case compact
    case regular
    case large(CGFloat)

    public var dimension: CGFloat {
        switch self {
        case .compact: DSSize.artworkCompact
        case .regular: DSSize.artworkRegular
        case .large(let side): side
        }
    }

    public var cornerRadius: CGFloat {
        switch self {
        case .compact, .regular: DSRadius.sm
        case .large: DSRadius.lg
        }
    }
}

/// 정사각 앨범아트. 이미지가 없거나 실패하면 음표 플레이스홀더를 보여 준다.
public struct DSArtwork: View {
    static let placeholderIconRatio: CGFloat = 0.4

    private let source: DSArtworkSource
    private let size: DSArtworkSize
    @Environment(\.dsImageLoader) private var imageLoader
    @State private var loader = ArtworkLoader()

    public init(_ source: DSArtworkSource, size: DSArtworkSize) {
        self.source = source
        self.size = size
    }

    public var body: some View {
        content
            .frame(width: size.dimension, height: size.dimension)
            .clipShape(RoundedRectangle(cornerRadius: size.cornerRadius, style: .continuous))
            .accessibilityHidden(true)
            .task(id: source) {
                let side = size.dimension
                await loader.load(source, targetSize: CGSize(width: side, height: side), using: imageLoader)
            }
    }

    @ViewBuilder
    private var content: some View {
        if let image = loader.phase.image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            DSColor.surfaceRaised.color
            DSIcon.note.image
                .resizable()
                .scaledToFit()
                .frame(width: size.dimension * Self.placeholderIconRatio)
                .foregroundStyle(DSColor.textSecondary.color)
        }
    }
}
