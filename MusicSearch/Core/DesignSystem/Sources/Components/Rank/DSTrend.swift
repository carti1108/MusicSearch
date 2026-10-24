/// 차트 순위 등락.
public enum DSTrend: Sendable, Equatable {
    case up(Int)
    case down(Int)
    case flat

    /// 이전 순위 − 현재 순위처럼 양수가 상승인 변동 폭으로 만든다.
    public init(delta: Int) {
        if delta > 0 {
            self = .up(delta)
        } else if delta < 0 {
            self = .down(Int(clamping: delta.magnitude))
        } else {
            self = .flat
        }
    }

    public var symbolText: String {
        switch self {
        case .up(let amount): "▲ \(amount)"
        case .down(let amount): "▼ \(amount)"
        case .flat: "–"
        }
    }

    public var color: DSColorToken {
        switch self {
        case .up: DSColor.trendUp
        case .down: DSColor.trendDown
        case .flat: DSColor.trendFlat
        }
    }

    public var accessibilityText: String {
        switch self {
        case .up(let amount): "\(amount)계단 상승"
        case .down(let amount): "\(amount)계단 하락"
        case .flat: "변동 없음"
        }
    }
}
