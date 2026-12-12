import Foundation
import Testing
@testable import KalendsMCP

/// On real files: what installing a new version does to the path is what the
/// watch has to see.
struct ExecutableWatchTests {

    /// A fresh folder holding one file, `kalends-mcp`.
    private func folder() throws -> (dir: URL, file: URL) {
        let dir = FileManager.default.temporaryDirectory
            .appending(path: "ExecutableWatchTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appending(path: "kalends-mcp")
        try Data("old".utf8).write(to: file)
        return (dir, file)
    }

    @Test("The file it started from is not replaced, even rewritten as is")
    func unchanged() throws {
        let (dir, file) = try folder()
        defer { try? FileManager.default.removeItem(at: dir) }
        let watch = ExecutableWatch(path: file.path(percentEncoded: false))
        #expect(!watch.isReplaced)
        // Written in place: same inode. Documented as not seen.
        let handle = try FileHandle(forWritingTo: file)
        try handle.write(contentsOf: Data("new".utf8))
        try handle.close()
        #expect(!watch.isReplaced)
    }

    @Test("A new file at the path, same name and content, is a replacement")
    func replaced() throws {
        let (dir, file) = try folder()
        defer { try? FileManager.default.removeItem(at: dir) }
        let watch = ExecutableWatch(path: file.path(percentEncoded: false))
        // What the Trash-then-unpack update does: the old file moves away, a
        // new one takes its name.
        let newer = dir.appending(path: "unpacked")
        try Data("old".utf8).write(to: newer)
        try FileManager.default.moveItem(at: file, to: dir.appending(path: "trashed"))
        try FileManager.default.moveItem(at: newer, to: file)
        #expect(watch.isReplaced)
    }

    @Test("A file that is gone is a replacement")
    func removed() throws {
        let (dir, file) = try folder()
        defer { try? FileManager.default.removeItem(at: dir) }
        let watch = ExecutableWatch(path: file.path(percentEncoded: false))
        try FileManager.default.removeItem(at: file)
        #expect(watch.isReplaced)
    }

    @Test("A file it could not read at the start never counts as replaced")
    func unreadableAtStart() throws {
        let (dir, file) = try folder()
        defer { try? FileManager.default.removeItem(at: dir) }
        let missing = dir.appending(path: "absent").path(percentEncoded: false)
        let watch = ExecutableWatch(path: missing)
        #expect(!watch.isReplaced)
        try FileManager.default.moveItem(at: file, to: dir.appending(path: "absent"))
        #expect(!watch.isReplaced)
    }
}
