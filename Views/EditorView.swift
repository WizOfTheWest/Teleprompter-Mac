import SwiftUI

struct EditorView: View {
    @Bindable var engine: TeleprompterEngine
    
    var body: some View {
        VStack(spacing: 0) {
            TextEditor(text: $engine.scriptText)
                // Mirrors the scrolling text font exactly
                .font(engine.getAppFont(size: engine.fontSize))
                .foregroundColor(engine.textColor)
                .padding(20)
                .scrollContentBackground(.hidden)
                .background(Color(NSColor.windowBackgroundColor))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )
                .padding()
        }
        .frame(minWidth: 600, minHeight: 400)
        .background(Color(NSColor.underPageBackgroundColor))
    }
}
