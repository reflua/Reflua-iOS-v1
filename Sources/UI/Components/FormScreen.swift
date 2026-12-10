import SwiftUI

/// 뒤로 가기 제목, 큰 안내 문구, 아래 고정 버튼이 있는 세부 화면의 공통 틀.
struct FormScreen<Content: View, Footer: View>: View {
    let title: String
    let heading: String
    let detail: String
    var tab = MainTab.bots
    var spacing: CGFloat = 20
    let actions: BotScreenActions
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        BottomNavigationScreen(tab: tab, onSelectTab: actions.onSelectMainTab) {
            BackTitleBar(title: title, weight: .bold, onBack: actions.onBack)

            ScrollView {
                VStack(alignment: .leading, spacing: spacing) {
                    VStack(alignment: .leading, spacing: Spacing.space8) {
                        Text(heading)
                            .typography(.h3)
                            .foregroundStyle(Color.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                        Text(detail)
                            .typography(.small)
                            .foregroundStyle(Color.textSecondary)
                    }
                    .padding(.bottom, 20 + spacing)

                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.space24)
                .padding(.top, Spacing.space24)
                .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)

            VStack(spacing: Spacing.space12) { footer }
                .padding(.horizontal, Spacing.space24)
                .padding(.vertical, Spacing.space16)
        }
    }
}
