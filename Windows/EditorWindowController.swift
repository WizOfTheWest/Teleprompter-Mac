import AppKit
import SwiftUI

class EditorWindowController: NSObject, NSWindowDelegate {
    static let shared = EditorWindowController()
    var window: NSWindow?
    
    func show(with engine: TeleprompterEngine) {
        if window == nil {
            let editorView = EditorView(engine: engine)
            let hostingController = NSHostingController(rootView: editorView)
            
            let newWindow = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            
            newWindow.title = "Teleprompter Editor"
            newWindow.center()
            newWindow.contentViewController = hostingController
            newWindow.delegate = self
            newWindow.isReleasedWhenClosed = false
            
            self.window = newWindow
        }
        
        NSApp.setActivationPolicy(.regular)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
