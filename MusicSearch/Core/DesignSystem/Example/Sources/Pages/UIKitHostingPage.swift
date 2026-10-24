import MSDesignSystem
import SwiftUI
import UIKit

/// UIKit 리스트 셀에 `UIHostingConfiguration`으로 `DSTrackRow`를 넣는다.
/// 빠르게 스크롤해 재사용된 셀에 다른 행의 이미지가 섞이지 않는지 확인한다.
struct UIKitHostingPage: View {
    var body: some View {
        HostedTrackList()
            .background(DSColor.backgroundBase.color)
            .navigationTitle("UIKitHosting")
            .navigationBarTitleDisplayMode(.inline)
    }
}

private struct HostedTrackList: UIViewRepresentable {
    static let rowCount = 100

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UICollectionView {
        var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
        configuration.showsSeparators = false
        configuration.backgroundColor = .clear
        let collectionView = UICollectionView(
            frame: .zero,
            collectionViewLayout: UICollectionViewCompositionalLayout.list(using: configuration)
        )
        collectionView.backgroundColor = .clear
        collectionView.dataSource = context.coordinator
        return collectionView
    }

    func updateUIView(_ uiView: UICollectionView, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, UICollectionViewDataSource {
        private let registration = UICollectionView.CellRegistration<UICollectionViewListCell, Int> { cell, _, index in
            cell.contentConfiguration = UIHostingConfiguration {
                DSTrackRow(title: "Track \(index)", subtitle: "Artist \(index)", artwork: Sample.artwork(index))
            }
            .margins(.horizontal, DSSpacing.md)
            .margins(.vertical, DSSpacing.xxs)
            cell.backgroundConfiguration = .clear()
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            HostedTrackList.rowCount
        }

        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: indexPath.item)
        }
    }
}
