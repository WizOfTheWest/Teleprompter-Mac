import SwiftUI
import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    var engine = TeleprompterEngine()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        EditorWindowController.shared.show(with: engine)
    }
}

@main
struct TeleprompterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        MenuBarExtra("Teleprompter", systemImage: "text.aligncenter") {
            SettingsPanelView(engine: appDelegate.engine)
        }
        .menuBarExtraStyle(.window) // Allows interactive sliders/dropdowns
    }
}
