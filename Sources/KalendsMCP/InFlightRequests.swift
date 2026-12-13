/// Counts the requests the agent has received and not yet answered, so it only
/// ever exits between them.
///
/// Requests from several connections are served at once, and a message cut
/// short by the agent exiting is lost: the bridge reconnects, but cannot know
/// whether a change it asked for was made.
struct InFlightRequests: Sendable {
    private(set) var count = 0

    mutating func begin() {
        count += 1
    }

    /// Ends one request. True when, with nothing else under way, the process
    /// may now exit for `reason`.
    mutating func end(restartingFor reason: RestartReason?) -> Bool {
        count = max(0, count - 1)
        return count == 0 && reason != nil
    }
}
