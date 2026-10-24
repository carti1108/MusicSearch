import UIKit

public extension UISegmentedControl {
    /// 선택 세그먼트는 흰색, 나머지는 약한 카드 배경으로 칠한다.
    func applyDSStyle() {
        selectedSegmentTintColor = DSColor.accentPrimary.uiColor
        backgroundColor = DSColor.cardWeakFill.uiColor
        setTitleTextAttributes([.foregroundColor: DSColor.textSecondary.uiColor], for: .normal)
        setTitleTextAttributes([.foregroundColor: DSColor.textOnAccent.uiColor], for: .selected)
    }
}
