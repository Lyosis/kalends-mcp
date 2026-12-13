import Foundation

/// Which file a path names: its device and inode.
///
/// Installing a new version — dragging it over in the Finder, or moving the old
/// one to the Trash and unpacking the zip — puts a new file at the path, with a
/// new inode, while the running agent goes on executing the old one. Measured
/// on 2026-12-13: `ditto`, unpacking a zip or copying a folder over the old
/// one, gives a new inode; `cp` over an existing file keeps it.
struct ExecutableIdentity: Equatable, Sendable {
    let device: UInt64
    let inode: UInt64

    /// The file at `path` now, or nil when there is none.
    static func of(_ path: String) -> ExecutableIdentity? {
        var info = stat()
        guard stat(path, &info) == 0 else { return nil }
        return ExecutableIdentity(device: UInt64(bitPattern: Int64(info.st_dev)), inode: info.st_ino)
    }
}
