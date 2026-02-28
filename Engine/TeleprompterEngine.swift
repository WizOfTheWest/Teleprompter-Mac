import SwiftUI
import AppKit
import QuartzCore
import Defaults
import KeyboardShortcuts
import Observation
import AVFoundation

// MARK: - Extensions
extension Defaults.Keys {
    static let scriptText = Key<String>("scriptText", default: "Welcome to the Teleprompter.\n\nYour text will scroll here continuously.")
    static let speed = Key<Double>("speed", default: 1.5)
    static let fontSize = Key<CGFloat>("fontSize", default: 22.0)
    static let isFloatingMode = Key<Bool>("isFloatingMode", default: false)
    static let isVoiceActivated = Key<Bool>("isVoiceActivated", default: false)
    static let textColorHex = Key<String>("textColorHex", default: "#FFFFFF")
    
    static let panelWidth = Key<CGFloat>("panelWidth", default: 400.0)
    static let panelHeight = Key<CGFloat>("panelHeight", default: 140.0)
    static let fontName = Key<String>("fontName", default: "Courier New")
}

extension KeyboardShortcuts.Name {
    static let togglePlayPause = Self("togglePlayPause", default: .init(.space, modifiers: [.command, .shift]))
    static let skipBackward = Self("skipBackward", default: .init(.leftArrow, modifiers: [.command, .shift]))
    static let skipForward = Self("skipForward", default: .init(.rightArrow, modifiers: [.command, .shift]))
    static let showEditor = Self("showEditor", default: .init(.e, modifiers: [.command, .shift]))
}

// MARK: - Engine
@Observable
final class TeleprompterEngine {
    var scriptText: String = Defaults[.scriptText] { didSet { Defaults[.scriptText] = scriptText } }
    var speed: Double = Defaults[.speed] { didSet { Defaults[.speed] = speed } }
    var fontSize: CGFloat = Defaults[.fontSize] { didSet { Defaults[.fontSize] = fontSize } }
    var isFloatingMode: Bool = Defaults[.isFloatingMode] { didSet { Defaults[.isFloatingMode] = isFloatingMode; updatePanelMode() } }
    var isVoiceActivated: Bool = Defaults[.isVoiceActivated] { didSet { Defaults[.isVoiceActivated] = isVoiceActivated; toggleAudioEngine() } }
    
    var panelWidth: CGFloat = Defaults[.panelWidth] { didSet { Defaults[.panelWidth] = panelWidth; OverlayPanelController.shared.resize(with: self) } }
    var panelHeight: CGFloat = Defaults[.panelHeight] { didSet { Defaults[.panelHeight] = panelHeight; OverlayPanelController.shared.resize(with: self) } }
    var fontName: String = Defaults[.fontName] { didSet { Defaults[.fontName] = fontName } }
    
    let availableFonts = ["System", "System Monospaced", "Menlo", "Monaco", "Helvetica", "Arial", "Avenir", "Courier New", "Verdana"]
    
    var textColor: Color {
        get { Color(hex: Defaults[.textColorHex]) ?? .white }
        set { Defaults[.textColorHex] = newValue.toHex() ?? "#FFFFFF" }
    }
    
    var isRunning: Bool = false {
            didSet {
                if isRunning {
                    // Always recreate the display link to reset the internal clock
                    setupDisplayLink()
                } else {
                    // Destroy the link when paused to prevent timestamp jumping
                    displayLink?.invalidate()
                    displayLink = nil
                }
            }
        }
        
    // Simply reset the offset. It will keep playing if it was already playing!
    func resetScroll() {
        scrollOffset = 0
    }
    
    var scrollOffset: CGFloat = 0
    var isPanelVisible: Bool = false {
        didSet {
            if isPanelVisible {
                OverlayPanelController.shared.show(with: self)
                startCountdown()
            } else {
                OverlayPanelController.shared.hide()
                isRunning = false
            }
        }
    }
    
    var isExpanded: Bool = false
    var isHovering: Bool = false
    var countdown: Int = 0
    
    // Voice Activation State
    var micLevel: CGFloat = 0.0
    private var audioEngine = AVAudioEngine()
    private var lastSpokeTimestamp: Date = Date()
    var voicePauseDelay: TimeInterval = 1.0
    
    private var displayLink: CADisplayLink?
    private var displayLinkTarget: DisplayLinkProxy?
    
    init() {
        setupHotkeys()
        if isVoiceActivated {
            toggleAudioEngine()
        }
    }
    
    deinit {
        displayLink?.invalidate()
        audioEngine.stop()
    }
    
    func getAppFont(size: CGFloat) -> Font {
        switch fontName {
        case "System": return .system(size: size, weight: .medium, design: .default)
        case "System Monospaced": return .system(size: size, weight: .medium, design: .monospaced)
        default: return .custom(fontName, size: size)
        }
    }
    
    // 🛠️ NEW: Reset to defaults logic
    func resetToDefaults() {
        speed = 1.5
        fontSize = 22.0
        panelWidth = 400.0
        panelHeight = 140.0
        fontName = "Courier New"
        textColor = .white
        isFloatingMode = false
    }
    
    func togglePlayPause() { if countdown > 0 { countdown = 0 }; isRunning.toggle() }
    func skipBackward() { scrollOffset = max(0, scrollOffset - pointsPerSecond() * 10.0) }
    func skipForward() { scrollOffset += pointsPerSecond() * 10.0 }
    
    func adjustSpeed(by step: Double) { speed = max(-5.0, min(5.0, speed + step)) }
    
    func startCountdown() {
        countdown = 3
        isRunning = false
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { timer.invalidate(); return }
            if self.countdown > 1 { self.countdown -= 1 }
            else { self.countdown = 0; self.isRunning = true; timer.invalidate() }
        }
    }
    
    private func updatePanelMode() {
        if isPanelVisible { OverlayPanelController.shared.updateStyle(isFloating: isFloatingMode, engine: self) }
    }
    
    private func toggleAudioEngine() {
        if isVoiceActivated {
            AVCaptureDevice.requestAccess(for: .audio) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted { self?.startAudioEngine() }
                    else { self?.isVoiceActivated = false; print("Microphone access denied.") }
                }
            }
        } else {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
            micLevel = 0.0
        }
    }
        
    private func startAudioEngine() {
        let inputNode = audioEngine.inputNode
        let format = inputNode.inputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frameLength = Int(buffer.frameLength)
            var rms: Float = 0.0
            for i in 0..<frameLength { rms += channelData[i] * channelData[i] }
            rms = sqrt(rms / Float(frameLength))
            let level = min(max(CGFloat(rms) * 15.0, 0.0), 1.0)
            
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.micLevel = level
                if level >= 0.05 { self.lastSpokeTimestamp = Date() }
            }
        }
        do { try audioEngine.start() } catch {
            print("Audio Engine failed to start: \(error.localizedDescription)")
            DispatchQueue.main.async { self.isVoiceActivated = false }
        }
    }
        
    private func pointsPerSecond() -> CGFloat {
        if speed == 0 { return 0 }
        if isHovering { return 0 }
        
        if isVoiceActivated {
            let timeSinceLastSpoke = Date().timeIntervalSince(lastSpokeTimestamp)
            if micLevel < 0.05 && timeSinceLastSpoke > voicePauseDelay { return 0 }
        }
        
        let absoluteSpeed = abs(CGFloat(speed))
        let speedMagnitude = 20.0 + (max(1.0, absoluteSpeed) - 1.0) * (160.0 / 9.0)
        let finalVelocity = speed > 0 ? speedMagnitude : -speedMagnitude
        return finalVelocity / 2.0
    }
    
    private func setupDisplayLink() {
        displayLinkTarget = DisplayLinkProxy { [weak self] deltaTime in
            guard let self = self, self.isRunning else { return }
            self.scrollOffset += self.pointsPerSecond() * CGFloat(deltaTime)
        }
        guard let screen = NSScreen.main else { return }
        let link = screen.displayLink(target: displayLinkTarget!, selector: #selector(DisplayLinkProxy.step(displaylink:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: RunLoop.main, forMode: RunLoop.Mode.common)
        self.displayLink = link
    }
    
    // 🛠️ FIXED: Completed the truncated function
    private func setupHotkeys() {
        KeyboardShortcuts.onKeyDown(for: .togglePlayPause) { [weak self] in self?.togglePlayPause() }
        KeyboardShortcuts.onKeyDown(for: .skipBackward) { [weak self] in self?.skipBackward() }
        KeyboardShortcuts.onKeyDown(for: .skipForward) { [weak self] in self?.skipForward() }
        KeyboardShortcuts.onKeyDown(for: .showEditor) { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async { EditorWindowController.shared.show(with: self) }
        }
    }
}

// 🛠️ FIXED: Restored the missing Color Extension
// MARK: - Color Extension
extension Color {
    init?(hex: String) {
        let hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        self.init(red: Double((rgb & 0xFF0000) >> 16) / 255.0, green: Double((rgb & 0x00FF00) >> 8) / 255.0, blue: Double(rgb & 0x0000FF) / 255.0)
    }
    
    func toHex() -> String? {
        // 1. Convert SwiftUI Color to NSColor
        // 2. Force the color into the standard RGB color space to guarantee we have R, G, and B components
        guard let rgbColor = NSColor(self).usingColorSpace(.deviceRGB) else {
            return "#FFFFFF" // Safe fallback if conversion fails
        }
        
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        // Extract the components safely
        rgbColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        return String(
            format: "#%02lX%02lX%02lX",
            lroundf(Float(red) * 255),
            lroundf(Float(green) * 255),
            lroundf(Float(blue) * 255)
        )
    }
}

// 🛠️ FIXED: Restored the missing DisplayLinkProxy
// MARK: - Proxy
private class DisplayLinkProxy: NSObject {
    var callback: (CFTimeInterval) -> Void
    private var lastTimestamp: CFTimeInterval = 0
    init(callback: @escaping (CFTimeInterval) -> Void) { self.callback = callback; super.init() }
    @objc func step(displaylink: CADisplayLink) {
        let current = displaylink.timestamp
        if lastTimestamp == 0 { lastTimestamp = current; return }
        let delta = current - lastTimestamp
        lastTimestamp = current
        callback(delta)
    }
}
