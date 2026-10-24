import MSDesignSystem
import SwiftUI

struct EmptyStatePage: View {
    var body: some View {
        CatalogPage(title: "EmptyState") {
            CatalogSection(label: "action=false") {
                DSEmptyState(icon: .search, title: "검색 결과가 없습니다", message: "다른 키워드로 검색해 보세요")
            }
            CatalogSection(label: "action=true") {
                DSEmptyState(icon: .folder, title: "폴더가 없습니다", message: "새 폴더를 만들어 보세요", actionTitle: "폴더 만들기") {}
            }
        }
    }
}
