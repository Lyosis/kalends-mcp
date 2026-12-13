/// Cuts the client's input into messages at each newline byte, and nowhere else.
///
/// MCP over stdio delimits messages with `\n`. `FileHandle.bytes.lines` also
/// ends a line at `\r`, U+0085, U+2028 and U+2029 — characters JSON allows
/// unescaped inside a string, and that Claude Desktop sends as they are.
/// Measured on 2026-12-13: a request whose query held U+2028 reached the
/// helper as two fragments, each answered with a parse error under a null id,
/// and the request itself was never answered.
///
/// Bytes are kept as they come and decoded only once a line is complete, so a
/// character spread over several bytes is never cut.
struct LineBuffer {
    private var pending: [UInt8] = []

    /// Takes one byte; returns the line it completes, without its `\n`.
    mutating func feed(_ byte: UInt8) -> String? {
        guard byte == 0x0A else {
            pending.append(byte)
            return nil
        }
        return take()
    }

    /// What is left once the input has ended without a final `\n`, if anything.
    mutating func finish() -> String? {
        pending.isEmpty ? nil : take()
    }

    private mutating func take() -> String {
        defer { pending.removeAll(keepingCapacity: true) }
        // Repairing, not failable: invalid UTF-8 becomes U+FFFD and the helper
        // answers with a parse error, where dropping the line would leave the
        // request unanswered.
        // swiftlint:disable:next optional_data_string_conversion
        return String(decoding: pending, as: UTF8.self)
    }
}
