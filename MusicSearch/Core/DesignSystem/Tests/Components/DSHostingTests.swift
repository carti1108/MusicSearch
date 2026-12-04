import SwiftUI
import Testing
import UIKit
@testable import MSDesignSystem

@MainActor
@Suite struct DSHostingTests {
    @Test func embedAddsChildWithClearBackground() {
        let parent = UIViewController()
        let child = UIHostingController(rootView: Text("child"))

        parent.dsEmbed(child)

        #expect(child.parent === parent)
        #expect(child.view.superview === parent.view)
        #expect(child.view.translatesAutoresizingMaskIntoConstraints == false)
        #expect(child.view.backgroundColor == .clear)
    }

    @Test func embedCanTargetAnotherContainer() {
        let parent = UIViewController()
        let container = UIView()
        parent.view.addSubview(container)
        let child = UIHostingController(rootView: Text("child"))

        parent.dsEmbed(child, in: container)

        #expect(child.view.superview === container)
    }

    /// 헤더·섹션 제목처럼 위아래에 다른 뷰가 붙는 호스팅 뷰는 내용 높이만큼만 차지해야 한다.
    @Test func hugContentHeightUsesIntrinsicSizeAndRequiredPriorities() {
        let host = UIHostingController(rootView: Text("header"))

        host.dsHugContentHeight()

        #expect(host.sizingOptions.contains(.intrinsicContentSize))
        #expect(host.view.contentHuggingPriority(for: .vertical) == .required)
        #expect(host.view.contentCompressionResistancePriority(for: .vertical) == .required)
    }
}
