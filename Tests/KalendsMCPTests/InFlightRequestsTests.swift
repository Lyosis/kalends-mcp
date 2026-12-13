import Testing
@testable import KalendsMCP

/// The agent exits only between requests, and only for a reason.
struct InFlightRequestsTests {

    @Test("No reason, no exit")
    func noReason() {
        var requests = InFlightRequests()
        requests.begin()
        let exits = requests.end(restartingFor: nil)
        #expect(!exits)
    }

    @Test("With a reason, exits once the only request is answered")
    func single() {
        var requests = InFlightRequests()
        requests.begin()
        let exits = requests.end(restartingFor: .executableReplaced)
        #expect(exits)
    }

    @Test("Waits for every request under way, then exits")
    func waitsForOthers() {
        var requests = InFlightRequests()
        requests.begin()
        requests.begin()
        let afterFirst = requests.end(restartingFor: .executableReplaced)
        #expect(!afterFirst)
        #expect(requests.count == 1)
        let afterSecond = requests.end(restartingFor: .executableReplaced)
        #expect(afterSecond)
    }

    @Test("A request arriving before the last one ends holds the exit back")
    func arrivalHoldsBack() {
        var requests = InFlightRequests()
        requests.begin()
        requests.begin()
        let afterFirst = requests.end(restartingFor: .accessGranted)
        #expect(!afterFirst)
        requests.begin()
        let afterLatecomer = requests.end(restartingFor: .accessGranted)
        #expect(!afterLatecomer)
        let afterLast = requests.end(restartingFor: .accessGranted)
        #expect(afterLast)
    }

    @Test("An unmatched end does not go below zero")
    func neverNegative() {
        var requests = InFlightRequests()
        let exits = requests.end(restartingFor: nil)
        #expect(!exits)
        #expect(requests.count == 0)
        requests.begin()
        #expect(requests.count == 1)
    }
}
