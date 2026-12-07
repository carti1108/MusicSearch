import MSDesignSystem
import SwiftUI

/// 아직 만들지 않은 화면 자리(결정 2). 2D 지도는 #44, 크레이트는 #45에서 바꾼다.
public struct ComingSoonView: View {
    let title: String

    public var body: some View {
        DSEmptyState(icon: .info, title: title, message: "준비 중입니다.")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DSColor.backgroundBase.color)
    }
}
