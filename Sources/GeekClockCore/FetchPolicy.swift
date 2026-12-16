import Foundation

/// When to ask claude.ai again. It is polled every 5 minutes, and sooner when
/// the user opens the panel and the numbers are more than a minute old. A
/// failed attempt is retried on the next tick; while it keeps failing, the
/// app goes back to every 5 minutes.
public struct RefreshSchedule: Equatable, Sendable {
    private static let interval: TimeInterval = 300
    private static let retryInterval: TimeInterval = 60
    /// Ticks land on whole minutes but a few milliseconds late each time, so
    /// an interval counted in ticks can come out a hair short.
    private static let tickSlack: TimeInterval = 5

    private var lastAttempt: Date?
    private var failuresInARow = 0

    public init() {}

    public func isDue(now: Date, panelOpened: Bool = false) -> Bool {
        guard let lastAttempt else { return true }
        let age = now.timeIntervalSince(lastAttempt)
        let wait = failuresInARow == 1 ? Self.retryInterval : Self.interval
        return age >= wait - Self.tickSlack || (panelOpened && age > 60)
    }

    public mutating func record(at date: Date, failed: Bool) {
        lastAttempt = date
        failuresInARow = failed ? failuresInARow + 1 : 0
    }
}

/// The first whole minute strictly after `date`, when the once-a-minute loop should fire.
public func nextMinute(after date: Date) -> Date {
    Date(timeIntervalSinceReferenceDate: (date.timeIntervalSinceReferenceDate / 60).rounded(.down) * 60 + 60)
}
