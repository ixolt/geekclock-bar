import Foundation
import Testing
@testable import GeekClockCore

private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

@Test func firstTickFetches() {
    #expect(RefreshSchedule().isDue(now: t0))
}

/// Ticks land on whole minutes, each a few milliseconds late, so five ticks
/// after a late one can be a hair under 300 s; that must still count.
@Test func pollsEveryFiveMinutes() {
    var schedule = RefreshSchedule()
    schedule.record(at: t0 + 0.3, failed: false)
    #expect(!schedule.isDue(now: t0 + 240.1))
    #expect(schedule.isDue(now: t0 + 300.1))
}

@Test func openingThePanelRefreshesNumbersOlderThanAMinute() {
    var schedule = RefreshSchedule()
    schedule.record(at: t0, failed: false)
    #expect(!schedule.isDue(now: t0 + 10, panelOpened: true))
    #expect(!schedule.isDue(now: t0 + 60, panelOpened: true))
    #expect(schedule.isDue(now: t0 + 61, panelOpened: true))
}

/// After waking, Wi-Fi may still be connecting; one minute is enough to try again.
@Test func aFailureIsRetriedOnTheNextTick() {
    var schedule = RefreshSchedule()
    schedule.record(at: t0 + 0.3, failed: true)
    #expect(!schedule.isDue(now: t0 + 30))
    #expect(schedule.isDue(now: t0 + 60.1))
}

/// While claude.ai stays down it is asked every five minutes, not every minute.
@Test func repeatedFailuresFallBackToFiveMinutes() {
    var schedule = RefreshSchedule()
    schedule.record(at: t0, failed: true)
    schedule.record(at: t0 + 60, failed: true)
    #expect(!schedule.isDue(now: t0 + 120))
    #expect(schedule.isDue(now: t0 + 360))
}

@Test func aSuccessStartsTheRetriesOver() {
    var schedule = RefreshSchedule()
    schedule.record(at: t0, failed: true)
    schedule.record(at: t0 + 60, failed: true)
    schedule.record(at: t0 + 360, failed: false)
    schedule.record(at: t0 + 660, failed: true)
    #expect(schedule.isDue(now: t0 + 720))
}

/// The clock shows HH:MM, so updates land on the minute rather than at launch time + 60 s.
@Test func ticksLandOnTheNextWholeMinute() {
    let minute = parseISODate("2026-10-25T03:31:00Z")!
    #expect(nextMinute(after: minute - 42.5) == minute)
    #expect(nextMinute(after: minute) == minute + 60)
}
