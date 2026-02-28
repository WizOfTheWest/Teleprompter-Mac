import SwiftUI
import KeyboardShortcuts // Make sure to import this

struct SettingsPanelView: View {
    @Bindable var engine: TeleprompterEngine
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Prompter Settings")
                .font(.headline)
            
            Divider()
            
            // Layout Settings
            Group {
                VStack(alignment: .leading, spacing: 4) {
                    HStack { Text("Width: \(Int(engine.panelWidth))px"); Spacer() }
                        .font(.caption)
                    Slider(value: $engine.panelWidth, in: 300...1200, step: 10)
                        .tint(.blue).controlSize(.small)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack { Text("Height: \(Int(engine.panelHeight))px"); Spacer() }
                        .font(.caption)
                    Slider(value: $engine.panelHeight, in: 100...800, step: 10)
                        .tint(.blue).controlSize(.small)
                }
            }
            
            Divider()
            
            // Typography & Scroll
            Group {
                Picker("Font", selection: $engine.fontName) {
                    ForEach(engine.availableFonts, id: \.self) { font in
                        Text(font).tag(font)
                    }
                }
                .font(.caption)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack { Text("Font Size: \(Int(engine.fontSize))pt"); Spacer() }
                        .font(.caption)
                    Slider(value: $engine.fontSize, in: 18...80, step: 1.0)
                        .tint(.blue).controlSize(.small)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack { Text("Speed: \(engine.speed, specifier: "%.1f")"); Spacer() }
                        .font(.caption)
                    Slider(value: $engine.speed, in: -5...5, step: 0.5)
                        .tint(.blue).controlSize(.small)
                }
                
                ColorPicker("Text Color", selection: $engine.textColor)
                    .font(.caption)
            }
            
            Divider()
            
            // Custom Shortcuts Section
            Group {
                Text("Shortcuts")
                    .font(.caption)
                    .bold()
                            
                Form {
                    KeyboardShortcuts.Recorder("Play/Pause:", name: .togglePlayPause)
                    KeyboardShortcuts.Recorder("Skip Back:", name: .skipBackward)
                    KeyboardShortcuts.Recorder("Skip Forward:", name: .skipForward)
                    KeyboardShortcuts.Recorder("Show Editor:", name: .showEditor)
                }
                .font(.caption)
            }
            
            Divider()
            
            // Toggles
            Group {
                Toggle("Floating Window", isOn: $engine.isFloatingMode)
                    .toggleStyle(.switch).controlSize(.small)
                
                Toggle("Voice Activated", isOn: $engine.isVoiceActivated)
                    .toggleStyle(.switch).controlSize(.small)
            }
            
            Divider()
            
            // Actions
                        Group {
                            // Playback Controls HStack
                            HStack(spacing: 8) {
                                Button(action: {
                                    if engine.countdown > 0 { engine.countdown = 0 }
                                    engine.isRunning.toggle()
                                }) {
                                    Image(systemName: engine.isRunning ? "pause.fill" : "play.fill")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.regular)
                                
                                Button(action: {
                                    engine.resetScroll()
                                }) {
                                    Image(systemName: "backward.end.fill")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.regular)
                            }
                            .padding(.bottom, 4)
                            
                            // Main Toggle Button
                            Button(engine.isPanelVisible ? "Hide Prompter" : "Show Prompter") {
                                if engine.isPanelVisible { engine.isPanelVisible = false }
                                else { engine.resetScroll(); engine.isPanelVisible = true }
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.regular)
                            .frame(maxWidth: .infinity)
                            
                            Button("Open Script Editor (⌘⇧E)") {
                                EditorWindowController.shared.show(with: engine)
                            }
                            .buttonStyle(.plain)
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 4)
                            
                            Button("Reset to Defaults") {
                                engine.resetToDefaults()
                            }
                            .buttonStyle(.plain)
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 2)
                            
                            Button("Quit") {
                                NSApplication.shared.terminate(nil)
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(.red)
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 2)
            }
        }
        .padding()
        .frame(width: 280)
    }
}
