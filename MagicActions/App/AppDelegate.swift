import AppKit

/// Reopening the app (Dock icon, Finder, Spotlight, Launchpad) always surfaces
/// the settings window, whether or not it was opened earlier in the session.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// The agent must never die just because its settings window was closed
    /// (e.g. by a gesture-dispatched Cmd+W landing on ourselves).
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        SettingsWindowController.shared.show()
        return false
    }
}
