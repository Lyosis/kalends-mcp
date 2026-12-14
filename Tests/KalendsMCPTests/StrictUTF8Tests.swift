import Darwin
import Testing
import KalendsSetup

/// Paths and arguments read from the kernel are compared to decide who may
/// connect: bytes that are not UTF-8 must give nil, never replacement text.
struct StrictUTF8Tests {
    @Test("UTF-8 text comes back unchanged", arguments: [
        "",
        "/Users/me/Applications/Kalends.app/Contents/MacOS/kalends-mcp-bridge",
        "/Users/Zoé/Calendrier",
        "e\u{301}",        // decomposed: kept as it was, not normalised
        "\u{FFFD}",        // the replacement character itself is valid text
        "\u{FEFF}x",       // a leading byte order mark is kept, not dropped
    ])
    func valid(_ text: String) {
        #expect(StrictUTF8.decode(Array(text.utf8)) == text)
    }

    @Test("Bytes that are not UTF-8 give nil", arguments: [
        [0x2F, 0x61, 0xFF],             // a byte UTF-8 never uses
        [0x2F, 0xE2, 0x82],             // a sequence cut short
        [0xC0, 0xAF],                   // an overlong "/"
        [0xED, 0xA0, 0x80],             // a UTF-16 surrogate
        [0xF4, 0x90, 0x80, 0x80],       // past U+10FFFF
        [0x80],                         // a continuation byte alone
    ] as [[UInt8]])
    func invalid(_ bytes: [UInt8]) {
        #expect(StrictUTF8.decode(bytes) == nil)
    }

    /// What the lossy decoding did: an invalid byte and U+FFFD read alike.
    @Test("An invalid byte and U+FFFD no longer read as the same text")
    func noReplacement() {
        let invalid: [UInt8] = Array("/x/a".utf8) + [0xFF]
        let replacement = Array("/x/a\u{FFFD}".utf8)
        #expect(StrictUTF8.decode(invalid) != StrictUTF8.decode(replacement))
    }

    /// Controls on real input: strict decoding still reads ordinary paths.
    @Test("This process's path and arguments still read")
    func realProcess() throws {
        let path = try #require(Ancestry.path(of: getpid()))
        #expect(path.hasPrefix("/"))
        let arguments = try #require(Ancestry.arguments(of: getpid()))
        #expect(!arguments.isEmpty)
        #expect(Ancestry.resolvedPath("/tmp") == "/private/tmp")
        #expect(!Ancestry.summary().contains("unreadable"))
    }

    /// Arguments, unlike file names on APFS, may hold any byte: a real
    /// process started with one that is not UTF-8 must read as unreadable.
    @Test("A real process with a non-UTF-8 argument has unreadable arguments")
    func realInvalidArgument() throws {
        let valid = try #require(Self.spawnWaiting(lastArgument: Array("ok-é".utf8)))
        defer { Self.stop(valid) }
        #expect(Ancestry.arguments(of: valid)?.last == "ok-é")

        let invalid = try #require(Self.spawnWaiting(lastArgument: Array("bad-".utf8) + [0xFF]))
        defer { Self.stop(invalid) }
        #expect(Ancestry.arguments(of: invalid) == nil)
    }

    /// `sh -c 'sleep 5; :' <argument>`: the `:` keeps the shell from
    /// replacing itself with `sleep`, so its own arguments stay as given.
    private static func spawnWaiting(lastArgument: [UInt8]) -> pid_t? {
        let words: [[UInt8]] = [
            Array("/bin/sh".utf8), Array("-c".utf8), Array("sleep 5; :".utf8), lastArgument,
        ]
        let strings = words.map { word -> UnsafeMutablePointer<CChar>? in
            let pointer = UnsafeMutablePointer<CChar>.allocate(capacity: word.count + 1)
            for (offset, byte) in word.enumerated() { pointer[offset] = CChar(bitPattern: byte) }
            pointer[word.count] = 0
            return pointer
        }
        defer { strings.forEach { $0?.deallocate() } }
        var pid: pid_t = 0
        let status = (strings + [nil]).withUnsafeBufferPointer { argv in
            posix_spawn(&pid, "/bin/sh", nil, nil,
                        UnsafeMutablePointer(mutating: argv.baseAddress), environ)
        }
        return status == 0 ? pid : nil
    }

    private static func stop(_ pid: pid_t) {
        kill(pid, SIGKILL)
        var status: Int32 = 0
        waitpid(pid, &status, 0)
    }
}
