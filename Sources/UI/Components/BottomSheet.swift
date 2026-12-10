import SwiftUI

/// 내용 높이에 맞춰 열리는 하단 시트의 공통 모양. `.sheet` 안에서 쓴다.
struct BottomSheet<Content: View>: View {
    @ViewBuilder let content: Content

    @State private var height: CGFloat = 254

    var body: some View {
        VStack(spacing: Spacing.space16) {
            Capsule()
                .fill(Color.borderDefault)
                .frame(width: 36, height: 4)
                .accessibilityHidden(true)

            content
        }
        .padding(.horizontal, Spacing.space24)
        .padding(.top, Spacing.space12)
        .padding(.bottom, Spacing.space24)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(height)])
        .presentationCornerRadius(20)
        .presentationBackground(Color.bgSurface)
    }
}
