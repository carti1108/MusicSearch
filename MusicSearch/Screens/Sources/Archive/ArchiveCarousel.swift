import MSDesignSystem
import SharedArchiveDomain
import SwiftUI
import UIKit

/// 커버 캐러셀. 디깅 화면 캐러셀과 같은 방식이다: 가운데 맞춤 페이징, 카드끼리 살짝 겹침,
/// `DSCoverFlow`로 회전·투명도·겹침 순서. 카드는 `DSTrackCard` overlay medium.
struct ArchiveCarousel: UIViewRepresentable {
    let items: [ArchiveItem]
    @Binding var centeredID: ArchiveItemID?
    let onSelect: (ArchiveItemID) -> Void
    let onDelete: (ArchiveItemID) -> Void

    static let cardSize = DSTrackCard.frameSize(layout: .overlay, size: .medium)
    private static let cardOverlap: CGFloat = -10

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UICollectionView {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout(context.coordinator))
        collectionView.backgroundColor = .clear
        collectionView.delegate = context.coordinator
        context.coordinator.attach(to: collectionView)
        return collectionView
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.apply(items)
    }

    private static func makeLayout(_ coordinator: Coordinator) -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { [weak coordinator] _, _ in
            let item = NSCollectionLayoutItem(layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1)
            ))
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: NSCollectionLayoutSize(
                    widthDimension: .absolute(cardSize.width), heightDimension: .absolute(cardSize.height)
                ),
                subitems: [item]
            )
            let section = NSCollectionLayoutSection(group: group)
            section.orthogonalScrollingBehavior = .groupPagingCentered
            section.interGroupSpacing = cardOverlap
            section.visibleItemsInvalidationHandler = { visibleItems, offset, environment in
                MainActor.assumeIsolated {
                    coordinator?.layoutVisibleItems(
                        visibleItems, offsetX: offset.x, containerWidth: environment.container.contentSize.width
                    )
                }
            }
            return section
        }
    }

    @MainActor
    final class Coordinator: NSObject, UICollectionViewDelegate {
        var parent: ArchiveCarousel
        private var dataSource: UICollectionViewDiffableDataSource<Int, ArchiveItemID>?
        private var itemsByID: [ArchiveItemID: ArchiveItem] = [:]
        /// 마지막으로 알린 가운데 카드. 같은 값을 거듭 알리지 않는다.
        private var lastReportedID: ArchiveItemID?

        init(parent: ArchiveCarousel) {
            self.parent = parent
        }

        func attach(to collectionView: UICollectionView) {
            let registration = UICollectionView.CellRegistration<UICollectionViewCell, ArchiveItemID> {
                [weak self] cell, _, id in
                guard let item = self?.itemsByID[id] else { return }
                cell.contentConfiguration = UIHostingConfiguration {
                    DSTrackCard(
                        title: item.title,
                        subtitle: item.subtitleText,
                        artwork: item.artworkSource,
                        layout: .overlay,
                        size: .medium
                    )
                }
                .margins(.all, 0)
            }
            dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, id in
                collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: id)
            }
        }

        func apply(_ items: [ArchiveItem]) {
            let ids = items.map(\.id)
            let changed = itemsByID != Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
            itemsByID = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
            guard let dataSource, changed || dataSource.snapshot().itemIdentifiers != ids else { return }
            var snapshot = NSDiffableDataSourceSnapshot<Int, ArchiveItemID>()
            snapshot.appendSections([0])
            snapshot.appendItems(ids)
            snapshot.reconfigureItems(ids.filter { dataSource.snapshot().itemIdentifiers.contains($0) })
            dataSource.apply(snapshot, animatingDifferences: false)
        }

        /// 디깅 캐러셀과 같이 보이는 카드마다 `DSCoverFlow`를 적용하고, 가운데에 가장 가까운 카드를 알린다.
        func layoutVisibleItems(_ items: [any NSCollectionLayoutVisibleItem], offsetX: CGFloat, containerWidth: CGFloat) {
            let centerX = offsetX + containerWidth / 2
            for item in items {
                let coverFlow = DSCoverFlow.transform(
                    itemMidX: item.frame.midX, centerX: centerX, containerWidth: containerWidth
                )
                item.transform3D = coverFlow.transform3D
                item.alpha = coverFlow.alpha
                item.zIndex = coverFlow.zIndex
            }
            let centered = items.min { abs($0.frame.midX - centerX) < abs($1.frame.midX - centerX) }
            guard let indexPath = centered?.indexPath,
                  let id = dataSource?.itemIdentifier(for: indexPath),
                  id != lastReportedID
            else { return }
            lastReportedID = id
            // 레이아웃 중에 SwiftUI 상태를 바꾸지 않도록 다음 차례로 미룬다.
            Task { @MainActor [weak self] in self?.parent.centeredID = id }
        }

        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            guard let id = dataSource?.itemIdentifier(for: indexPath) else { return }
            parent.onSelect(id)
        }

        func collectionView(
            _ collectionView: UICollectionView,
            contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
            point: CGPoint
        ) -> UIContextMenuConfiguration? {
            guard let indexPath = indexPaths.first, let id = dataSource?.itemIdentifier(for: indexPath) else { return nil }
            return UIContextMenuConfiguration(actionProvider: { [weak self] _ in
                UIMenu(children: [
                    UIAction(title: "삭제", image: UIImage(systemName: "trash"), attributes: .destructive) { _ in
                        self?.parent.onDelete(id)
                    },
                ])
            })
        }
    }
}
