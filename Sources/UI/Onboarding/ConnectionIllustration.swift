import SwiftUI

struct ConnectionIllustration: View {
    var body: some View {
        VStack(spacing: 0) {
            step("카카오톡 계정")
            arrow.frame(height: 52)
            step("나의 가상 기기")
            arrow.frame(height: 56)
            Text("Worker → 나의 봇")
                .typography(.small)
                .foregroundStyle(Color.textOnBrand)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(Color.bgBrand, in: RoundedRectangle(cornerRadius: Radius.radius8))
        }
        .padding(.horizontal, Spacing.space32)
        .padding(.vertical, 28)
    }

    private var arrow: some View {
        Text("↓")
            .typography(.h3)
            .foregroundStyle(Color.bgBrand)
            .accessibilityHidden(true)
    }

    private func step(_ title: String) -> some View {
        Text(title)
            .typography(.large)
            .foregroundStyle(Color.textPrimary)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(Color.bgSurface, in: RoundedRectangle(cornerRadius: Radius.radius12))
    }
}

#Preview {
    ConnectionIllustration()
}
