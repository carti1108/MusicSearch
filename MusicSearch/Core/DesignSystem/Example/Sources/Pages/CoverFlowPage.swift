import MSDesignSystem
import SwiftUI
import UIKit

struct CoverFlowPage: View {
    var body: some View {
        CoverFlowCollection()
            .background(DSBlurredBackdrop(.weather(.rain)))
            .navigationTitle("CoverFlow")
            .navigationBarTitleDisplayMode(.inline)
    }
}

/// 날씨·디깅 캐러셀과 같은 레이아웃(`.groupPagingCentered`, 간격 −40)에 `DSCoverFlow.transform`을 적용한다.
private struct CoverFlowCollection: UIViewRepresentable {
    static let itemCount = 10
    static let groupWidthRatio: CGFloat = 0.65
    static let groupHeight: CGFloat = 320
    static let interGroupSpacing: CGFloat = -40

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UICollectionView {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout())
        collectionView.backgroundColor = .clear
        collectionView.dataSource = context.coordinator
        return collectionView
    }

    func updateUIView(_ uiView: UICollectionView, context: Context) {}

    private static func makeLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { _, environment in
            let item = NSCollectionLayoutItem(
                layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1))
            )
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: NSCollectionLayoutSize(
                    widthDimension: .absolute(environment.container.contentSize.width * groupWidthRatio),
                    heightDimension: .absolute(groupHeight)
                ),
                subitems: [item]
            )
            let section = NSCollectionLayoutSection(group: group)
            section.orthogonalScrollingBehavior = .groupPagingCentered
            section.interGroupSpacing = interGroupSpacing
            section.visibleItemsInvalidationHandler = { items, offset, environment in
                let containerWidth = environment.container.contentSize.width
                let centerX = offset.x + containerWidth / 2
                for item in items {
                    let transform = DSCoverFlow.transform(itemMidX: item.frame.midX, centerX: centerX, containerWidth: containerWidth)
                    item.transform3D = transform.transform3D
                    item.alpha = transform.alpha
                    item.zIndex = transform.zIndex
                }
            }
            return section
        }
    }

    @MainActor
    final class Coordinator: NSObject, UICollectionViewDataSource {
        private let registration = UICollectionView.CellRegistration<UICollectionViewCell, Int> { cell, _, index in
            cell.contentConfiguration = UIHostingConfiguration {
                DSTrackCard(title: "Track \(index + 1)", subtitle: "Artist", artwork: Sample.artwork(50 + index), layout: .caption)
            }
            .margins(.all, 0)
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            CoverFlowCollection.itemCount
        }

        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: indexPath.item)
        }
    }
}
