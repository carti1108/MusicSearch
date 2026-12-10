import CoreGraphics

/// 지도 글자 자리 잡기(MAP-001). 겹친 두 글자를 겹친 폭이 작은 방향으로 반씩 밀어낸다.
/// 글자는 평면과 함께 확대·축소되므로 원래 크기에서 한 번 풀면 모든 배율에서 겹치지 않는다.
enum GenreLabelLayout {
    /// 글자 사이에 남길 간격(평면 좌표).
    static let gap: CGFloat = 4
    /// 촘촘한 곳에서 끝없이 돌지 않게 하는 상한.
    static let maximumPasses = 200

    /// 입력 순서대로 겹치지 않게 옮긴 자리를 돌려준다. 겹치지 않은 글자는 움직이지 않는다.
    static func separate(_ frames: [CGRect]) -> [CGRect] {
        var result = frames
        for _ in 0..<maximumPasses {
            guard pushApartOnce(&result) else { break }
        }
        return result
    }

    /// 겹친 쌍을 한 번씩 밀어낸다. 하나라도 옮겼으면 true.
    private static func pushApartOnce(_ frames: inout [CGRect]) -> Bool {
        var moved = false
        for i in frames.indices {
            for j in frames.indices where j > i {
                guard let shift = separation(frames[i], frames[j]) else { continue }
                frames[i] = frames[i].offsetBy(dx: -shift.dx, dy: -shift.dy)
                frames[j] = frames[j].offsetBy(dx: shift.dx, dy: shift.dy)
                moved = true
            }
        }
        return moved
    }

    /// 두 글자가 간격까지 포함해 겹치면 뒤 글자를 옮길 양(앞 글자는 반대로 같은 양). 안 겹치면 nil.
    private static func separation(_ a: CGRect, _ b: CGRect) -> CGVector? {
        let paddedA = a.insetBy(dx: -gap / 2, dy: -gap / 2)
        let paddedB = b.insetBy(dx: -gap / 2, dy: -gap / 2)
        guard paddedA.intersects(paddedB) else { return nil }
        let overlapX = min(paddedA.maxX, paddedB.maxX) - max(paddedA.minX, paddedB.minX)
        let overlapY = min(paddedA.maxY, paddedB.maxY) - max(paddedA.minY, paddedB.minY)
        if overlapY <= overlapX {
            let direction: CGFloat = a.midY <= b.midY ? 1 : -1
            return CGVector(dx: 0, dy: direction * overlapY / 2)
        }
        let direction: CGFloat = a.midX <= b.midX ? 1 : -1
        return CGVector(dx: direction * overlapX / 2, dy: 0)
    }
}
