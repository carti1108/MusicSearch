/// 본문은 바이트 배열이다. `Data`를 쓰지 않아 Foundation 없이 만들 수 있다.
public struct HTTPResponse: Equatable, Sendable {
    public let status: Int
    public let body: [UInt8]

    public init(status: Int, body: [UInt8]) {
        self.status = status
        self.body = body
    }
}
