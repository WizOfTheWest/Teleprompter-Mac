import SwiftUI

struct OverlayView: View {
    @Environment(TeleprompterEngine.self) private var environmentEngine
    
    var body: some View {
        @Bindable var engine = environmentEngine
        
        ZStack(alignment: .bottom) {
            
            // Middle: Clean Text Area
            VStack(spacing: 0) {
                if !engine.isFloatingMode { Spacer().frame(height: 44) }
                ScrollingTextView()
                    .padding(.bottom, 16) // Reverted to standard padding
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Countdown overlay
            if engine.countdown > 0 {
                Text("\(engine.countdown)")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white)
                    .transition(.scale.combined(with: .opacity))
                    .animation(.easeInOut, value: engine.countdown)
                    .offset(y: -((engine.panelHeight / 2) - 30))
            }
            
            // Floating Window Management Controls (Only visible on hover)
            if engine.isHovering && engine.isFloatingMode {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: { engine.isFloatingMode = false }) {
                            Image(systemName: "arrow.up.right.and.arrow.down.left")
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .padding()
                    }
                    Spacer()
                }
            }
        }
        .frame(
            minWidth: engine.isFloatingMode ? 300 : engine.panelWidth,
            maxWidth: engine.isFloatingMode ? .infinity : engine.panelWidth,
            minHeight: engine.isFloatingMode ? 140 : engine.panelHeight,
            maxHeight: engine.isFloatingMode ? .infinity : engine.panelHeight
        )
        .background(Color.black.opacity(engine.isFloatingMode ? 0.8 : 1.0))
        .clipShape(
            .rect(
                topLeadingRadius: engine.isFloatingMode ? 16 : 0,
                bottomLeadingRadius: 16,
                bottomTrailingRadius: 16,
                topTrailingRadius: engine.isFloatingMode ? 16 : 0
            )
        )
        .onHover { hovering in engine.isHovering = hovering }
    }
}
