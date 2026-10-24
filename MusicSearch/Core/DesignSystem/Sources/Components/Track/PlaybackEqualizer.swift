import SwiftUI

/// 재생 중 표시용 막대 3개. 동작 줄이기가 켜져 있으면 멈춘다.
struct PlaybackEqualizer: View {
    static let barWidth: CGFloat = 3
    static let barSpacing: CGFloat = 2
    static let barCornerRadius: CGFloat = 1
    static let restingHeights: [CGFloat] = [8, 14, 5]
    static let peakHeights: [CGFloat] = [14, 6, 12]
    static let maxHeight: CGFloat = 14
    static let cycleDuration: Double = 0.45

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAnimating = false

    var body: some View {
        HStack(alignment: .bottom, spacing: Self.barSpacing) {
            ForEach(Self.restingHeights.indices, id: \.self) { index in
                RoundedRectangle(cornerRadius: Self.barCornerRadius)
                    .fill(DSColor.accentTint.color)
                    .frame(
                        width: Self.barWidth,
                        height: isAnimating ? Self.peakHeights[index] : Self.restingHeights[index]
                    )
            }
        }
        .frame(height: Self.maxHeight, alignment: .bottom)
        .accessibilityHidden(true)
        .onAppear { updateAnimation(reduceMotion: reduceMotion) }
        .onChange(of: reduceMotion) { _, newValue in updateAnimation(reduceMotion: newValue) }
    }

    private func updateAnimation(reduceMotion: Bool) {
        guard !reduceMotion else {
            withAnimation(nil) { isAnimating = false }
            return
        }
        withAnimation(.easeInOut(duration: Self.cycleDuration).repeatForever(autoreverses: true)) {
            isAnimating = true
        }
    }
}
