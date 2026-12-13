import Testing
@testable import KalendsBridge

/// The client's input is cut at `\n` and nowhere else.
struct LineBufferTests {

    /// Feeds `input` byte by byte, then ends it; every line that came out.
    private func lines(_ input: String) -> [String] {
        var buffer = LineBuffer()
        var out = input.utf8.compactMap { buffer.feed($0) }
        if let last = buffer.finish() { out.append(last) }
        return out
    }

    @Test(
        "Line and paragraph separators inside a message do not end it",
        arguments: ["\u{2028}", "\u{2029}", "\u{0085}", "\r"])
    func separatorsStay(separator: String) {
        let message = #"{"id":7,"params":{"query":"a"# + separator + #"b"}}"#
        #expect(lines(message + "\n") == [message])
    }

    @Test("Each \\n ends one message")
    func newlineSplits() {
        #expect(lines("{\"id\":1}\n{\"id\":2}\n") == ["{\"id\":1}", "{\"id\":2}"])
    }

    @Test("A \\r\\n ending leaves the \\r for the bridge to trim")
    func crlf() {
        #expect(lines("{\"id\":1}\r\n") == ["{\"id\":1}\r"])
    }

    @Test("A character of several bytes comes out whole")
    func multibyte() {
        #expect(lines("Réunion 📅 née\n") == ["Réunion 📅 née"])
    }

    @Test("A last line without \\n is still delivered, and only once")
    func unterminated() {
        var buffer = LineBuffer()
        let first = "{\"id\":1}".utf8.compactMap { buffer.feed($0) }
        #expect(first.isEmpty)
        let last = buffer.finish()
        #expect(last == "{\"id\":1}")
        let again = buffer.finish()
        #expect(again == nil)
    }

    @Test("Nothing left over means nothing at the end")
    func nothingLeft() {
        var buffer = LineBuffer()
        let line = "x\n".utf8.compactMap { buffer.feed($0) }
        #expect(line == ["x"])
        let last = buffer.finish()
        #expect(last == nil)
    }
}
