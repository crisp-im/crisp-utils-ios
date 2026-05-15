import CrispUtils
import Foundation
import Testing

struct AnyEncodableTests {
  @Test func anyEncodableForwardsToWrappedValue() throws {
    let data = try JSONEncoder().encode(AnyEncodable(["k": 42]))
    let back = try JSONDecoder().decode([String: Int].self, from: data)
    #expect(back == ["k": 42])
  }
}
