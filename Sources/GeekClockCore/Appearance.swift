import Foundation

/// What the menu bar item shows next to the pixel monster.
public enum MenuBarStyle: String, CaseIterable, Codable, Sendable {
    case numbers, bars, countdown, barsAndNumbers

    public var title: String {
        switch self {
        case .numbers: "Two numbers"
        case .bars: "Mini bars"
        case .countdown: "Number + countdown"
        case .barsAndNumbers: "Bars + numbers"
        }
    }

    public var showsBars: Bool { self == .bars || self == .barsAndNumbers }
}

/// The layout of the 240×240 image sent to the clock.
public enum ClockFaceStyle: String, CaseIterable, Codable, Sendable {
    case rings, bigNumber, bars, minimal, time, gauge, columns, tiles, mood

    public var title: String {
        switch self {
        case .rings: "Rings"
        case .bigNumber: "Big number"
        case .bars: "Bars"
        case .minimal: "Minimal"
        case .time: "Time first"
        case .gauge: "Gauge"
        case .columns: "Columns"
        case .tiles: "Tiles"
        case .mood: "Mood monster (animated)"
        }
    }

    /// Sent as a looping GIF rather than a JPEG.
    public var isAnimated: Bool { self == .mood }
}

/// The text beside the menu bar icon, or nil when the style has none.
public func menuBarText(_ style: MenuBarStyle, main: BlockDisplay, second: BlockDisplay) -> String? {
    switch style {
    case .bars:
        return nil
    case .numbers, .barsAndNumbers:
        return formatPercent(main) + " · " + formatPercent(second)
    case .countdown:
        guard case .value(_, let minutes?, _) = main, !formatCountdown(minutes: minutes).isEmpty else {
            return formatPercent(main)
        }
        return formatPercent(main) + " · " + formatCountdown(minutes: minutes)
    }
}
