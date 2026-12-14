import Testing
@testable import KalendsMCP

/// Before, 30.5 looked for 31-minute openings with a success.
struct OpeningLengthTests {
    private func read(_ value: JSONValue) throws -> Int {
        try OpeningLength.read(.object(["durationMinutes": value]))
    }

    @Test("Absent or null is refused: the length is required")
    func absent() {
        #expect(throws: ToolFailure.self) { try OpeningLength.read(.object([:])) }
        #expect(throws: ToolFailure.self) { try read(.null) }
    }

    @Test("Whole minutes from 1 are kept", arguments: [
        (JSONValue.int(1), 1), (.int(30), 30), (.double(30), 30), (.int(1440), 1440),
    ])
    func kept(_ value: JSONValue, _ expected: Int) throws {
        #expect(try read(value) == expected)
    }

    @Test("Anything else is refused, never rounded", arguments: [
        JSONValue.int(0), .int(-30), .double(30.5), .double(0.4),
        .double(1e300), .string("30"), .bool(true),
    ])
    func refused(_ value: JSONValue) {
        #expect(throws: ToolFailure.self) { try read(value) }
    }
}
