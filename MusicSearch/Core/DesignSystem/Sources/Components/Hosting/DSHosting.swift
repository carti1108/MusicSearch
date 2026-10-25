import SwiftUI
import UIKit

/// UIKit 화면에 SwiftUI 컴포넌트를 자식 `UIHostingController`로 끼울 때 쓰는 공통 절차.
public extension UIViewController {
    /// 자식으로 붙이고 배경을 투명하게 한다. 위치 제약은 호출하는 쪽이 건다.
    func dsEmbed(_ child: UIViewController, in container: UIView? = nil) {
        self.addChild(child)
        child.view.backgroundColor = .clear
        child.view.translatesAutoresizingMaskIntoConstraints = false
        (container ?? self.view).addSubview(child.view)
        child.didMove(toParent: self)
    }
}

public extension UIHostingController {
    /// 내용 높이만큼만 차지하게 한다. 위아래에 다른 뷰가 붙는 헤더·섹션 제목에 쓴다.
    /// (없으면 남는 공간까지 늘어나 내용이 세로 가운데에 그려진다.)
    func dsHugContentHeight() {
        self.sizingOptions = .intrinsicContentSize
        self.view.setContentHuggingPriority(.required, for: .vertical)
        self.view.setContentCompressionResistancePriority(.required, for: .vertical)
    }
}
