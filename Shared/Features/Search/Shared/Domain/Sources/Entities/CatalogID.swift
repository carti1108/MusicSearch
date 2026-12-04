/// 외부 음악 카탈로그의 항목 ID. 출처(`itunes` 등)와 그 출처 안의 값.
public struct CatalogID: Hashable, Sendable {
    public let provider: String
    public let value: String

    public init(provider: String, value: String) {
        self.provider = provider
        self.value = value
    }
}
