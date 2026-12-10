import SwiftUI

struct RefluaNavigationBar: View {
    let title: String
    let onBack: () -> Void

    var body: some View {
        Text(title)
            .typography(.small, weight: .semiBold)
            .foregroundStyle(Color.textPrimary)
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity, minHeight: 44)
            .overlay(alignment: .leading) {
                Button(action: onBack) {
                    Image(.arrowBack)
                        .foregroundStyle(Color.textPrimary)
                        .frame(width: 12, height: 24)
                        .padding(.horizontal, Spacing.space16)
                        .frame(height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로 가기")
                .padding(.leading, Spacing.space8)
            }
            .padding(.top, Spacing.space12)
    }
}

#Preview {
    RefluaNavigationBar(title: "계정 연결") {}
}
