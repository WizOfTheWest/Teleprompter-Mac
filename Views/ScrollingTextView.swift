import SwiftUI

struct ScrollingTextView: View {
    @Environment(TeleprompterEngine.self) private var engine
    
    var body: some View {
        GeometryReader { geometry in
            Text(engine.scriptText)
                // 🛠️ Dynamically loads the user's chosen font
                .font(engine.getAppFont(size: engine.fontSize))
                .foregroundColor(engine.textColor)
                .multilineTextAlignment(.center)
                .frame(width: geometry.size.width, alignment: .top)
                .fixedSize(horizontal: false, vertical: true)
                .offset(y: (geometry.size.height / 2) - engine.scrollOffset)
        }
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .black, location: engine.isFloatingMode ? 0.05 : 0.20),
                    .init(color: .black, location: 0.80),
                    .init(color: .clear, location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}
