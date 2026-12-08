import UIKit

/// Example 첫 화면. 상황별로 화면을 여는 버튼과, 리스너가 마지막으로 받은 이벤트를 보인다.
@MainActor
final class ExampleMenuViewController: UIViewController {
    struct Item {
        let title: String
        let action: () -> Void
    }

    private let menuTitle: String
    private let items: [Item]
    private let logLabel = UILabel()

    init(title: String, items: [Item]) {
        menuTitle = title
        self.items = items
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let titleLabel = UILabel()
        titleLabel.text = menuTitle
        titleLabel.font = .preferredFont(forTextStyle: .title1)
        titleLabel.textColor = .label

        logLabel.text = "마지막 이벤트: 없음"
        logLabel.numberOfLines = 0
        logLabel.font = .preferredFont(forTextStyle: .footnote)
        logLabel.textColor = .secondaryLabel

        let stack = UIStackView(arrangedSubviews: [titleLabel] + items.map(makeButton) + [logLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
        ])
    }

    func log(_ message: String) {
        logLabel.text = "마지막 이벤트: \(message)"
    }

    private func makeButton(_ item: Item) -> UIButton {
        var configuration = UIButton.Configuration.gray()
        configuration.title = item.title
        return UIButton(configuration: configuration, primaryAction: UIAction { _ in item.action() })
    }
}
