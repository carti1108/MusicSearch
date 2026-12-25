import SharedSearchData

/// 요청 경로별 iTunes 응답. `capacity`를 넘으면 가장 먼저 넣은 것부터 지운다.
// shortcut: 만료 시간이 없어 앱을 켜 둔 동안 새 발매가 보이지 않을 수 있다. 앱을 다시 켜면 비워진다. 문제가 되면 넣은 시각으로 만료시킨다.
struct ITunesResponseCache {
    private let capacity: Int
    private var bodies: [String: ITunesBody] = [:]
    private var paths: [String] = []

    init(capacity: Int) {
        self.capacity = capacity
    }

    func body(for path: String) -> ITunesBody? {
        bodies[path]
    }

    mutating func insert(_ body: ITunesBody, for path: String) {
        if bodies.updateValue(body, forKey: path) == nil { paths.append(path) }
        if paths.count > capacity { bodies[paths.removeFirst()] = nil }
    }
}
