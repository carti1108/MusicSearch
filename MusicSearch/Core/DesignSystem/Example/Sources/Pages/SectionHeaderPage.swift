import MSDesignSystem
import SwiftUI

struct SectionHeaderPage: View {
    var body: some View {
        CatalogPage(title: "SectionHeader") {
            CatalogSection(label: "action=none") {
                DSSectionHeader("최근 기록한 음악")
            }
            CatalogSection(label: "action=text") {
                DSSectionHeader("최근 기록한 음악", action: .text("전체 보기") {})
            }
            CatalogSection(label: "action=icon") {
                DSSectionHeader("보관함", action: .icon(.filter, accessibilityLabel: "필터") {})
            }
        }
    }
}
