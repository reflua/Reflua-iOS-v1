import SwiftUI

/// 로그인부터 기기 인증까지 함께 쓰는 화면 틀.
struct AccountLinkScreen<Content: View, Footer: View>: View {
    let title: String
    let subtitle: String
    var topPadding: CGFloat = 36
    let onBack: () -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            RefluaNavigationBar(title: "계정 연결", onBack: onBack)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title)
                        .typography(.h3)
                        .foregroundStyle(Color.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(subtitle)
                        .typography(.small)
                        .foregroundStyle(Color.textSecondary)
                        .padding(.top, 10)
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.space24)
                .padding(.top, topPadding)
                .padding(.bottom, Spacing.space24)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)

            footer
                .padding(.horizontal, Spacing.space24)
                .padding(.top, Spacing.space8)
                .padding(.bottom, 10)
        }
        .background(Color.bgPage)
    }
}
