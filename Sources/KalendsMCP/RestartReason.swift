/// Why the agent ends itself so that launchd starts a new one.
enum RestartReason: Equatable, Sendable {
    /// A new version was installed over this one.
    case executableReplaced
    /// Calendar access was granted after this process read it. See `FreshAccessState`.
    case accessGranted

    var logMessage: String {
        switch self {
        case .executableReplaced: "the executable was replaced: a new version is installed"
        case .accessGranted: "calendar access was granted since this agent started"
        }
    }
}
