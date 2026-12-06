// 데이터 계층만 JSON 코덱 때문에 Foundation을 쓴다(carti-RIBs-Swift ADR-0032).
// Linux·Wasm에서는 가벼운 FoundationEssentials, Apple 플랫폼에서는 Foundation이다.
#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

public enum JSONCoding {
    /// 읽을 수 없으면 nil.
    public static func decode<Value: Decodable>(_ type: Value.Type, from bytes: [UInt8]) -> Value? {
        try? JSONDecoder().decode(type, from: Data(bytes))
    }

    /// 인코딩할 수 없으면 nil.
    public static func encode(_ value: some Encodable) -> String? {
        guard let data = try? JSONEncoder().encode(value) else { return nil }
        return String(decoding: data, as: UTF8.self)
    }
}
