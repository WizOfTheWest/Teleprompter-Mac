import AppKit
import SwiftUI

class OverlayPanelController {
    static let shared = OverlayPanelController()
    private var panel: NSPanel?
    
    func show(with engine: TeleprompterEngine) {
        if panel == nil {
            let overlayView = OverlayView().environment(engine)
            let hostingController = NSHostingController(rootView: overlayView)
            
            let panelRect = NSRect(x: 0, y: 0, width: engine.panelWidth, height: engine.panelHeight)
            let newPanel = NSPanel(contentRect: panelRect, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            
            newPanel.level = .statusBar
            newPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            newPanel.backgroundColor = .clear
            newPanel.isOpaque = false
            newPanel.hasShadow = false
            newPanel.contentViewController = hostingController
            newPanel.sharingType = .none
            
            self.panel = newPanel
            updateStyle(isFloating: engine.isFloatingMode, engine: engine)
        }
        panel?.orderFront(nil)
    }
    
    func hide() { panel?.orderOut(nil) }
    
    func resize(with engine: TeleprompterEngine) {
        guard let panel = panel else { return }
        if !engine.isFloatingMode {
            panel.setContentSize(NSSize(width: engine.panelWidth, height: engine.panelHeight))
            positionNotchMode()
        }
    }
    
    func updateStyle(isFloating: Bool, engine: TeleprompterEngine) {
        guard let panel = panel else { return }
        if isFloating {
            panel.styleMask.insert(.resizable)
            panel.isMovableByWindowBackground = true
        } else {
            panel.styleMask.remove(.resizable)
            panel.isMovableByWindowBackground = false
            panel.setContentSize(NSSize(width: engine.panelWidth, height: engine.panelHeight))
            positionNotchMode()
        }
    }
    
    private func positionNotchMode() {
        guard let panel = panel, let screen = NSScreen.main else { return }
        let screenRect = screen.frame
        let panelWidth: CGFloat = panel.frame.width
        let panelHeight: CGFloat = panel.frame.height
        let xPos = screenRect.midX - (panelWidth / 2)
        let yPos = screenRect.maxY - panelHeight
        panel.setFrameOrigin(NSPoint(x: xPos, y: yPos))
    }
}
