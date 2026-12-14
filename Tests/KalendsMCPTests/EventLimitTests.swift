import Testing
@testable import KalendsMCP

/// Before, 2.5 returned 3 events, 0 returned 1 and a string returned the
/// default 100 — each time with a success.
struct EventLimitTests {
    private func read(_ value: JSONValue) throws -> Int {
        try EventLimit.read(.object(["limit": value]))
    }

    @Test("Absent or null means the default")
    func absent() throws {
        #expect(try EventLimit.read(.object([:])) == 100)
        #expect(try read(.null) == 100)
    }

    @Test("Whole numbers from 1 are kept, capped at 500", arguments: [
        (JSONValue.int(1), 1), (.int(2), 2), (.double(2), 2), (.int(500), 500),
        (.int(501), 500), (.int(Int.max), 500),
    ])
    func kept(_ value: JSONValue, _ expected: Int) throws {
        #expect(try read(value) == expected)
    }

    @Test("Anything else is refused, never rounded, raised or defaulted", arguments: [
        JSONValue.int(0), .int(-5), .double(-0.0), .double(2.5), .double(0.5),
        .double(1e300), .string("10"), .string("abc"), .bool(true),
    ])
    func refused(_ value: JSONValue) {
        #expect(throws: ToolFailure.self) { try read(value) }
    }
}
