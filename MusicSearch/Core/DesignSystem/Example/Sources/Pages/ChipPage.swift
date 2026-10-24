import MSDesignSystem
import SwiftUI

struct ChipPage: View {
    @State private var tags = ["R&B", "새벽", "드라이브"]

    var body: some View {
        CatalogPage(title: "Chip") {
            CatalogSection(label: "kind=filter (selected true / false)") {
                HStack(spacing: DSSpacing.xs) {
                    DSChip("전체", kind: .filter(isSelected: true))
                    DSChip("R&B", kind: .filter(isSelected: false))
                    DSChip("Pop", kind: .filter(isSelected: false))
                }
            }
            CatalogSection(label: "kind=tag") {
                DSChip("R&B", kind: .tag)
            }
            CatalogSection(label: "kind=input") {
                HStack(spacing: DSSpacing.xs) {
                    ForEach(tags, id: \.self) { tag in
                        DSChip(tag, kind: .input) { tags.removeAll { $0 == tag } }
                    }
                }
            }
        }
    }
}
