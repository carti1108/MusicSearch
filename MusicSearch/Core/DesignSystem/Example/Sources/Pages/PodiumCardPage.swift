import MSDesignSystem
import SwiftUI

struct PodiumCardPage: View {
    private static let podiumSpacing: CGFloat = -4
    private static let podiumHeight: CGFloat = 260

    var body: some View {
        CatalogPage(title: "PodiumCard") {
            CatalogSection(label: "place=second / first / third (배치 쪽에서 scale·offset 적용)") {
                HStack(alignment: .center, spacing: Self.podiumSpacing) {
                    ForEach([DSPodiumPlace.second, .first, .third], id: \.self) { place in
                        DSPodiumCard(place: place, name: name(for: place), artwork: Sample.artwork(20 + place.rawValue), trend: trend(for: place))
                            .scaleEffect(place.layoutScale)
                            .offset(y: place.verticalOffset)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: Self.podiumHeight)
            }
        }
    }

    private func name(for place: DSPodiumPlace) -> String {
        switch place {
        case .first: "Ariana Grande"
        case .second: "Olivia Rodrigo"
        case .third: "Sabrina Carpenter"
        }
    }

    private func trend(for place: DSPodiumPlace) -> DSTrend {
        switch place {
        case .first: .flat
        case .second: .up(2)
        case .third: .down(1)
        }
    }
}
