import KalendsIPC
import KalendsSetup
import Foundation
import os
import XPC

/// Ends the agent between requests, so launchd starts a new one, when:
///
/// - a new version was installed over it — registering again does not restart
///   an agent that is already registered (see `ExecutableWatch`);
/// - calendar access was granted since it started — the only way it sees the
///   grant (see `FreshAccessState`).
///
/// The agent is started on demand: launchd runs it again, from the path it was
/// registered from, on the next message, and the bridge reconnects on its own.
/// The request that reveals the reason is still answered by this process.
enum AgentRestart {

    private struct State {
        var startedAt: ContinuousClock.Instant?
        var executable: ExecutableWatch?
        var accessRestartRequested = false
        var requests = InFlightRequests()
    }

    private static let state = OSAllocatedUnfairLock(initialState: State())

    /// Called once, as the agent starts serving.
    static func markStarted() {
        let executable = Bundle.main.executablePath.map(ExecutableWatch.init(path:))
        if executable == nil {
            log("cannot locate this executable: a new version will only take over at the next login")
        }
        state.withLock {
            $0.startedAt = .now
            $0.executable = executable
        }
    }

    /// How long the agent has been serving; zero if it is not the agent.
    static var uptime: Duration {
        state.withLock { $0.startedAt.map { $0.duration(to: .now) } ?? .zero }
    }

    static func request() {
        state.withLock { $0.accessRestartRequested = true }
    }

    /// As a request arrives, before any work on it.
    static func begin() {
        state.withLock { $0.requests.begin() }
    }

    /// Once a request is done with: after its reply was handed over, or when
    /// there was none to send. Ends the process once the reply is on its way,
    /// if there is a reason to and no other request is under way.
    static func finish(on connection: xpc_connection_t) {
        xpc_connection_send_barrier(connection) {
            let reason = pendingReason()
            state.withLock {
                guard $0.requests.end(restartingFor: reason), let reason else { return }
                // Still holding the lock: a request arriving now waits in
                // begin() and never starts work that exiting would cut short.
                log("restarting: \(reason.logMessage)")
                exit(EXIT_SUCCESS)
            }
        }
    }

    private static func pendingReason() -> RestartReason? {
        let (executable, accessRequested) = state.withLock { ($0.executable, $0.accessRestartRequested) }
        if executable?.isReplaced == true {
            return .executableReplaced
        }
        // Asked for only while this process cannot read the calendar — and
        // checked once more here.
        if accessRequested, !CalendarPermission.current().canRead {
            return .accessGranted
        }
        return nil
    }
}
