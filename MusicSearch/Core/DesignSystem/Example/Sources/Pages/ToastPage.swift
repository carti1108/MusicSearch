import MSDesignSystem
import SwiftUI

struct ToastPage: View {
    @State private var presented: DSToastItem?

    var body: some View {
        CatalogPage(title: "Toast") {
            CatalogSection(label: "kind=info / success / error") {
                VStack(spacing: DSSpacing.sm) {
                    DSToast(DSToastItem(message: "검색어를 입력해 주세요"))
                    DSToast(DSToastItem(message: "보관함에 담았어요", kind: .success, actionTitle: "실행 취소")) {}
                    DSToast(DSToastItem(message: "불러오지 못했어요", kind: .error, actionTitle: "재시도")) {}
                }
            }
            CatalogSection(label: "dsToast (연속으로 눌러 보기)") {
                HStack(spacing: DSSpacing.sm) {
                    DSButton("토스트 A", kind: .secondary) { presented = DSToastItem(message: "첫 번째 토스트") }
                    DSButton("토스트 B", kind: .secondary) {
                        presented = DSToastItem(message: "두 번째 토스트", kind: .success, actionTitle: "실행 취소")
                    }
                }
            }
        }
        .dsToast($presented)
    }
}
