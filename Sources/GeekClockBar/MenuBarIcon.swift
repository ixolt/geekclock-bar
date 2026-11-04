import GeekClockCore
import SwiftUI

/// The menu bar item, fed from the model.
struct MenuBarIcon: View {
    @ObservedObject var model: AppModel

    var body: some View {
        let limits = model.isSignedIn ? model.usage.menuBarLimits(now: model.now) : (main: .unknown, second: .unknown)
        MenuBarLabel(style: model.menuBarStyle, main: limits.main, second: limits.second,
                     dimmed: model.isSignedIn && model.usage.isStale(now: model.now))
    }
}
