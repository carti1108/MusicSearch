import MSDesignSystem
import SwiftUI

struct ButtonPage: View {
    var body: some View {
        CatalogPage(title: "Button") {
            CatalogSection(label: "kind=primary / secondary / destructive") {
                HStack(spacing: DSSpacing.sm) {
                    DSButton("저장") {}
                    DSButton("취소", kind: .secondary) {}
                    DSButton("삭제", kind: .destructive) {}
                }
            }
            CatalogSection(label: "state=disabled") {
                HStack(spacing: DSSpacing.sm) {
                    DSButton("저장") {}
                    DSButton("삭제", kind: .destructive) {}
                }
                .disabled(true)
            }
            CatalogSection(label: "state=loading") {
                DSButton("저장", isLoading: true) {}
            }
            CatalogSection(label: "kind=icon (glass) / floating") {
                HStack(spacing: DSSpacing.md) {
                    DSIconButton(.search, accessibilityLabel: "검색") {}
                    DSIconButton(.folder, accessibilityLabel: "폴더") {}
                    DSIconButton(.back, accessibilityLabel: "뒤로") {}
                    DSIconButton(.close, accessibilityLabel: "닫기") {}
                    DSIconButton(.plus, kind: .floating, accessibilityLabel: "기록 추가") {}
                }
            }
        }
    }
}
