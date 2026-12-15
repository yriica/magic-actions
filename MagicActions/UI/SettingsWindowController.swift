import AppKit
import SwiftUI

/// Owns the settings window in AppKit instead of a SwiftUI `Window` scene.
///
/// On macOS 27 the menu bar's `openWindow(id:)` activated the app without
/// creating any window, and a reopen from Finder / Spotlight never created one
/// either (the window only existed if it had been opened earlier in the
/// session). Every entry point now goes through `show()`, which builds the
/// window on first use and always brings it to the front.
@MainActor
final class SettingsWindowController {
    static let shared = SettingsWindowController()

    /// Set by AppState at launch; the window's SwiftUI content observes it.
    weak var appState: AppState?

    private var window: NSWindow?
    private static let autosaveName = "settings"

    var isVisible: Bool { window?.isVisible ?? false }

    func show() {
        guard let appState else {
            NSLog("MagicActions: settings requested before AppState was ready")
            return
        }
        let window = self.window ?? makeWindow(appState: appState)
        self.window = window
        if window.isMiniaturized {
            window.deminiaturize(nil)
        }
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        // An accessory (menu-bar-only) app may be refused activation; still
        // put the window on screen so the user can click into it.
        window.orderFrontRegardless()
    }

    private func makeWindow(appState: AppState) -> NSWindow {
        let root = SettingsRootView()
            .environmentObject(appState)
            .frame(minWidth: 820, minHeight: 560)
        let hosting = NSHostingController(rootView: root)
        // Only the minimum size comes from SwiftUI; the window keeps its own
        // (autosaved) frame instead of being resized by the content.
        hosting.sizingOptions = [.minSize]

        let window = NSWindow(contentViewController: hosting)
        window.title = "MagicActions"
        window.identifier = NSUserInterfaceItemIdentifier(Self.autosaveName)
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.isReleasedWhenClosed = false
        window.contentMinSize = NSSize(width: 820, height: 560)
        // Same autosave key the former SwiftUI scene used ("NSWindow Frame settings").
        if !window.setFrameUsingName(Self.autosaveName) {
            window.setContentSize(NSSize(width: 900, height: 612))
            window.center()
        }
        window.setFrameAutosaveName(Self.autosaveName)
        return window
    }
}
