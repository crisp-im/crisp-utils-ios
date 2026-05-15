import CrispUtils
import Foundation
import Testing

struct JSONValueTests {
  @Test func decodesScalarsArraysAndDictionaries() throws {
    let json = """
    { "i": 7, "s": "hi", "b": true, "d": 2.5, "arr": [1, 2], "obj": { "k": false } }
    """.data(using: .utf8)!

    let decoded = try JSONDecoder().decode(JSONDictionary.self, from: json)

    #expect(decoded["i"] == .int(7))
    #expect(decoded["s"] == .string("hi"))
    #expect(decoded["b"] == .bool(true))
    #expect(decoded["d"] == .double(2.5))
    #expect(decoded["arr"] == .array([.int(1), .int(2)]))
    #expect(decoded["obj"] == .dictionary(["k": .bool(false)]))
  }

  @Test func valueUnwrapsNestedStructures() throws {
    let json = #"{ "arr": [1, "x"], "obj": { "k": true } }"#.data(using: .utf8)!
    let decoded = try JSONDecoder().decode(JSONDictionary.self, from: json)

    let arr = try #require(decoded["arr"]?.value as? [Any])
    #expect(arr.count == 2)
    #expect(arr[0] as? Int == 1)
    #expect(arr[1] as? String == "x")

    let obj = try #require(decoded["obj"]?.value as? [String: Any])
    #expect(obj["k"] as? Bool == true)
  }

  @Test func decodesNull() throws {
    let json = #"{ "n": null }"#.data(using: .utf8)!
    let decoded = try JSONDecoder().decode(JSONDictionary.self, from: json)
    #expect(decoded["n"] == .null)
    #expect(decoded["n"]?.value is NSNull)
  }
}
