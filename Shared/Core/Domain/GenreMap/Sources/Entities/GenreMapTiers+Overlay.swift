/// 대분류 이름을 둘 자리(MAP-001). 좌표는 서버 좌표(-1~1)와 같은 공간이다.
public struct GenreCategoryCenter: Equatable, Sendable {
    public let categoryID: String
    public let x: Double
    public let y: Double

    public init(categoryID: String, x: Double, y: Double) {
        self.categoryID = categoryID
        self.x = x
        self.y = y
    }
}

/// 지도에 그리는 연결선 하나(MAP-001). `fromID`는 늘 내 영역 세부장르다.
public struct GenreConnection: Equatable, Sendable {
    public let fromID: String
    public let toID: String

    public init(fromID: String, toID: String) {
        self.fromID = fromID
        self.toID = toID
    }
}

extension GenreMapTiers {
    /// 대분류마다 속한 세부장르 좌표의 x·y 중앙값. 대분류가 처음 나온 지도 순서다.
    public var categoryCenters: [GenreCategoryCenter] {
        var order: [String] = []
        var points: [String: [(x: Double, y: Double)]] = [:]
        for genre in genres {
            let categoryID = genre.node.categoryId
            if points[categoryID] == nil { order.append(categoryID) }
            points[categoryID, default: []].append((genre.node.x, genre.node.y))
        }
        return order.map { categoryID in
            let members = points[categoryID] ?? []
            return GenreCategoryCenter(categoryID: categoryID, x: median(members.map(\.x)), y: median(members.map(\.y)))
        }
    }

    /// 내 영역 세부장르의 `neighborIds`·`parentIds` 중 내 영역이거나 인접 미개척인 장르로 잇는 선.
    /// 같은 두 장르는 방향과 관계없이 한 번만 잇는다. 원거리 장르로는 잇지 않는다.
    public var connections: [GenreConnection] {
        let tiers = Dictionary(genres.map { ($0.node.id, $0.tier) }, uniquingKeysWith: { first, _ in first })
        var seen: Set<Set<String>> = []
        var result: [GenreConnection] = []
        for genre in genres {
            guard case .mine = genre.tier else { continue }
            for target in genre.node.neighborIds + genre.node.parentIds {
                guard let tier = tiers[target], tier != .distant, target != genre.node.id else { continue }
                guard seen.insert([genre.node.id, target]).inserted else { continue }
                result.append(GenreConnection(fromID: genre.node.id, toID: target))
            }
        }
        return result
    }

    /// 값이 짝수 개면 가운데 두 값의 평균. 비었으면 0.
    private func median(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let sorted = values.sorted()
        let middle = sorted.count / 2
        return sorted.count.isMultiple(of: 2) ? (sorted[middle - 1] + sorted[middle]) / 2 : sorted[middle]
    }
}
