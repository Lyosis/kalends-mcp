import Testing
@testable import KalendsMCP

/// Every integer went through a Double: Int.max was refused as not whole, and
/// 2^53 + 1 came back as 2^53.
struct WholeNumberTests {
    private func read(_ value: JSONValue) throws -> Int? {
        try WholeNumber.read(.object(["n": value]), "n", unit: "things")
    }

    @Test("Integers are kept exactly, however large", arguments: [
        0, -1, 9_007_199_254_740_993, Int.max, Int.min,
    ])
    func exact(_ value: Int) throws {
        #expect(try read(.int(value)) == value)
    }

    @Test("A whole double is kept, any other is refused")
    func doubles() throws {
        #expect(try read(.double(8)) == 8)
        #expect(throws: ToolFailure.self) { try read(.double(8.5)) }
        #expect(throws: ToolFailure.self) { try read(.double(1e300)) }
        #expect(throws: ToolFailure.self) { try read(.double(.nan)) }
    }
}
