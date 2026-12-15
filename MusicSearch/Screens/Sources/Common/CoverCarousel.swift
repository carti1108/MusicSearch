import MSDesignSystem
import SwiftUI
import UIKit

/// 커버 캐러셀. 아카이브·크레이트가 같이 쓴다. 디깅 화면 캐러셀과 같은 방식이다:
/// 가운데 맞춤 페이징, 카드끼리 살짝 겹침, `DSCoverFlow`로 회전·투명도·겹침 순서.
/// `centeredID`를 밖에서 바꾸면(이전·다음 버튼) 그 카드로 넘긴다.
struct CoverCarousel<Item: Identifiable & Equatable, Card: View>: UIViewRepresentable where Item.ID: Sendable {
    let items: [Item]
    @Binding var centeredID: Item.ID?
    let cardSize: CGSize
    let card: (Item) -> Card
    let onSelect: (Item.ID) -> Void
    /// 길게 눌렀을 때 메뉴. 없으면 nil.
    var contextMenu: ((Item.ID) -> UIMenu?)?

    private static var cardOverlap: CGFloat { -10 }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UICollectionView {
        let collectionView = UICollectionView(
            frame: .zero, collectionViewLayout: Self.makeLayout(context.coordinator, cardSize: cardSize)
        )
        collectionView.backgroundColor = .clear
        // 가로 넘기기는 섹션 안 스크롤이 맡는다. 바깥 세로 스크롤은 막는다.
        collectionView.isScrollEnabled = false
        collectionView.delegate = context.coordinator
        context.coordinator.attach(to: collectionView)
        return collectionView
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.apply(items)
        context.coordinator.scrollIfNeeded(to: centeredID, in: collectionView)
    }

    private static func makeLayout(_ coordinator: Coordinator, cardSize: CGSize) -> UICollectionViewLayout {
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
        var parent: CoverCarousel
        private var dataSource: UICollectionViewDiffableDataSource<Int, Item.ID>?
        private var itemsByID: [Item.ID: Item] = [:]
        /// 마지막으로 알린 가운데 카드. 같은 값을 거듭 알리지 않는다.
        private var lastReportedID: Item.ID?
        /// 코드로 넘기는 중인 카드. 지나가는 카드는 가운데로 알리지 않는다.
        private var scrollTargetID: Item.ID?

        init(parent: CoverCarousel) {
            self.parent = parent
        }

        func attach(to collectionView: UICollectionView) {
            let registration = UICollectionView.CellRegistration<UICollectionViewCell, Item.ID> { [weak self] cell, _, id in
                guard let self, let item = itemsByID[id] else { return }
                let card = parent.card
                cell.contentConfiguration = UIHostingConfiguration { card(item) }.margins(.all, 0)
            }
            dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, id in
                collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: id)
            }
        }

        /// 순서가 바뀌면 다시 깔고, 내용만 바뀐 카드는 그 카드만 다시 그린다.
        func apply(_ items: [Item]) {
            guard let dataSource else { return }
            let ids = items.map(\.id)
            let next = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            let changed = Set(ids.filter { itemsByID[$0] != nil && itemsByID[$0] != next[$0] })
            itemsByID = next
            var snapshot = dataSource.snapshot()
            if snapshot.itemIdentifiers != ids {
                snapshot = NSDiffableDataSourceSnapshot<Int, Item.ID>()
                snapshot.appendSections([0])
                snapshot.appendItems(ids)
            } else if changed.isEmpty {
                return
            }
            snapshot.reconfigureItems(Array(changed.filter(snapshot.itemIdentifiers.contains)))
            dataSource.apply(snapshot, animatingDifferences: false)
        }

        func scrollIfNeeded(to id: Item.ID?, in collectionView: UICollectionView) {
            guard let id, id != lastReportedID, id != scrollTargetID,
                  let indexPath = dataSource?.indexPath(for: id)
            else { return }
            scrollTargetID = id
            collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        }

        /// 보이는 카드마다 `DSCoverFlow`를 적용하고, 가운데에 가장 가까운 카드를 알린다.
        func layoutVisibleItems(_ items: [any NSCollectionLayoutVisibleItem], offsetX: CGFloat, containerWidth: CGFloat) {
            let centerX = offsetX + containerWidth / 2
            for item in items {
                let coverFlow = DSCoverFlow.transform(itemMidX: item.frame.midX, centerX: centerX, containerWidth: containerWidth)
                item.transform3D = coverFlow.transform3D
                item.alpha = coverFlow.alpha
                item.zIndex = coverFlow.zIndex
            }
            let centered = items.min { abs($0.frame.midX - centerX) < abs($1.frame.midX - centerX) }
            guard let indexPath = centered?.indexPath,
                  let id = dataSource?.itemIdentifier(for: indexPath),
                  id != lastReportedID
            else { return }
            if let scrollTargetID {
                guard id == scrollTargetID else { return }
                self.scrollTargetID = nil
            }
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
            guard let contextMenu = parent.contextMenu,
                  let indexPath = indexPaths.first,
                  let id = dataSource?.itemIdentifier(for: indexPath),
                  let menu = contextMenu(id)
            else { return nil }
            return UIContextMenuConfiguration(actionProvider: { _ in menu })
        }
    }
}
