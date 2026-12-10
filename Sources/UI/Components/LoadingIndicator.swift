import SwiftUI

struct LoadingIndicator: View {
    @State private var isAnimating = false

    var body: some View {
        Image(.loadingTrack)
            .overlay {
                Image(.loadingArc)
                    .frame(width: 61, height: 61, alignment: .topTrailing)
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isAnimating)
            }
            .onAppear { isAnimating = true }
            .accessibilityHidden(true)
    }
}

#Preview {
    LoadingIndicator()
}
