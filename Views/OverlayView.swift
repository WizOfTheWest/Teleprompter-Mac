import SwiftUI

struct OverlayView: View {
    @Environment(TeleprompterEngine.self) private var environmentEngine
    
    var body: some View {
        @Bindable var engine = environmentEngine
        
        ZStack {
            HStack(spacing: 20) {
                // Left: Voice Feedback Only
                VStack(spacing: 8) {
                    if engine.isVoiceActivated {
                        GeometryReader { geo in
                            ZStack(alignment: .bottom) {
                                Rectangle().fill(Color.gray.opacity(0.3))
                                Rectangle().fill(Color.green)
                                    .frame(height: geo.size.height * engine.micLevel)
                                    .animation(.linear(duration: 0.1), value: engine.micLevel)
                            }
                        }
                        .frame(width: 10, height: 40)
                        .cornerRadius(5)
                    }
                }
                .frame(width: 50)
                .padding(.leading, 16)
                .padding(.top, engine.isFloatingMode ? 16 : 24)
                
                // Middle: Text Area
                VStack(spacing: 0) {
                    if !engine.isFloatingMode { Spacer().frame(height: 44) }
                    ScrollingTextView()
                        .padding(.bottom, 16)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Right: Invisible spacer
                Spacer()
                    .frame(width: 50)
                    .padding(.trailing, 16)
            }
            // 🛠️ Dynamic constraints based on sliders
            .frame(
                minWidth: engine.isFloatingMode ? 300 : engine.panelWidth,
                maxWidth: engine.isFloatingMode ? .infinity : engine.panelWidth,
                minHeight: engine.isFloatingMode ? 140 : engine.panelHeight,
                maxHeight: engine.isFloatingMode ? .infinity : engine.panelHeight,
                alignment: .top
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
            
            if engine.countdown > 0 {
                Text("\(engine.countdown)")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white)
                    .transition(.scale.combined(with: .opacity))
                    .animation(.easeInOut, value: engine.countdown)
            }
        }
    }
}
