import SwiftUI

@main
struct MagicActionsApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState()

    var body: some Scene {
        MenuBarExtra(isInserted: menuBarIconBinding) {
            MenuBarView()
                .environmentObject(appState)
        } label: {
            Image(systemName: "computermouse.fill")
        }
    }

    private var menuBarIconBinding: Binding<Bool> {
        Binding(
            get: { appState.config.settings.showMenuBarIcon },
            set: { appState.config.settings.showMenuBarIcon = $0 }
        )
    }
}
