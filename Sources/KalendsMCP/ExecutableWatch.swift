import Foundation

/// Tells whether the agent's own executable has been replaced since it started.
///
/// Registering again does not restart an agent that is already registered, so
/// without this a new version would only take over at the next login — with
/// the old one running from the Trash meanwhile (observed on 2026-12-12).
struct ExecutableWatch: Sendable {
    let path: String
    private let original: ExecutableIdentity?

    init(path: String) {
        self.path = path
        self.original = ExecutableIdentity.of(path)
    }

    /// True once the file at `path` is no longer the one this process started
    /// from: replaced, or gone.
    ///
    /// Never true when the original could not be read: a check that cannot
    /// tell must not restart the agent, nor do so at every call.
    var isReplaced: Bool {
        guard let original else { return false }
        return ExecutableIdentity.of(path) != original
    }
}
