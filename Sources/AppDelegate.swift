import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Owned here rather than by a view, so files opened from Finder land in it even while SwiftUI
    /// is still creating the window, and nothing is lost when SwiftUI rebuilds the window's views.
    let workspace = Workspace()

    func application(_ application: NSApplication, open urls: [URL]) {
        workspace.open(urls)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Fill the screen once the window exists (SwiftUI creates it after this callback).
        DispatchQueue.main.async {
            guard let window = NSApp.windows.first,
                  let screen = window.screen ?? NSScreen.main else { return }
            window.setFrame(screen.visibleFrame, display: true)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
