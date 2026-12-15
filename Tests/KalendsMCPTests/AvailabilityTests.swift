import Testing
@testable import KalendsMCP

/// Which events make the person unavailable when looking for openings.
/// Measured on 2026-10-25: birthdays and public holidays are all-day events
/// whose calendar records no availability ("unknown"), and they used to empty
/// the whole day around them. Cancelled events and declined invitations used
/// to block like any other.
struct AvailabilityTests {
    private static let availabilities = ["busy", "free", "tentative", "unavailable", "unknown"]

    /// An event still on, and not declined.
    private func blocks(_ availability: String, allDay isAllDay: Bool) -> Bool {
        CalendarAccess.blocksTime(
            availability: availability, isAllDay: isAllDay, isCancelled: false, declinedByMe: false)
    }

    @Test("Busy, tentative and unavailable block, all-day or not", arguments: [
        ("busy", false), ("busy", true),
        ("tentative", false), ("tentative", true),
        ("unavailable", false), ("unavailable", true),
    ])
    func blocking(_ availability: String, _ isAllDay: Bool) {
        #expect(blocks(availability, allDay: isAllDay))
    }

    @Test("Free never blocks", arguments: [false, true])
    func free(_ isAllDay: Bool) {
        #expect(!blocks("free", allDay: isAllDay))
    }

    @Test("An all-day marker with no availability — a birthday, a holiday — does not block")
    func allDayMarker() {
        #expect(!blocks("unknown", allDay: true))
    }

    @Test("A timed event with no availability still blocks")
    func timedWithoutAvailability() {
        #expect(blocks("unknown", allDay: false))
    }

    @Test("A cancelled event never blocks, whatever its availability", arguments: availabilities)
    func cancelled(_ availability: String) {
        for isAllDay in [false, true] {
            #expect(!CalendarAccess.blocksTime(
                availability: availability, isAllDay: isAllDay, isCancelled: true, declinedByMe: false))
        }
    }

    @Test("A declined invitation never blocks, whatever its availability", arguments: availabilities)
    func declined(_ availability: String) {
        for isAllDay in [false, true] {
            #expect(!CalendarAccess.blocksTime(
                availability: availability, isAllDay: isAllDay, isCancelled: false, declinedByMe: true))
        }
    }
}
