import MSDesignSystem
import SwiftUI

struct SearchFieldPage: View {
    @State private var emptyText = ""
    @State private var filledText = "NewJeans"

    var body: some View {
        CatalogPage(title: "SearchField") {
            CatalogSection(label: "state=empty (탭하면 focused)") {
                DSSearchField(text: $emptyText)
            }
            CatalogSection(label: "state=filled") {
                DSSearchField(text: $filledText)
            }
        }
    }
}
