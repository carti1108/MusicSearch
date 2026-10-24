import MSDesignSystem
import SwiftUI

struct CatalogView: View {
    var body: some View {
        NavigationStack {
            List(CatalogEntry.allCases) { entry in
                NavigationLink(entry.rawValue, value: entry)
            }
            .navigationTitle("Design System")
            .navigationDestination(for: CatalogEntry.self) { entry in
                entry.page
            }
        }
    }
}

/// 페이지 공통 틀. 툴바의 토글로 기본 ↔ 접근성 글자 크기를 바꾼다.
struct CatalogPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @State private var usesAccessibilitySize = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                content
            }
            .padding(DSSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(DSColor.backgroundBase.color)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                usesAccessibilitySize.toggle()
            } label: {
                Image(systemName: usesAccessibilitySize ? "textformat.size.larger" : "textformat.size")
            }
            .accessibilityLabel("글자 크기 바꾸기")
        }
        .dynamicTypeSize(usesAccessibilitySize ? .accessibility3 : .large)
    }
}

/// 변형 하나에 붙이는 이름표.
struct CatalogSection<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(label)
                .dsTypography(DSTypography.monoSm)
                .foregroundStyle(DSColor.textSecondary.color)
            content
        }
    }
}

enum Sample {
    static func artwork(_ seed: Int) -> DSArtworkSource {
        .remote(URL(string: "https://picsum.photos/seed/\(seed)/200"))
    }
}
