import SwiftUI

/// 설정 세부 화면의 공통 틀. 안내 문구와 아래 고정 버튼은 필요할 때만 넣는다.
struct SettingScreen<Content: View, Footer: View>: View {
    let title: String
    var heading: String?
    var detail: String?
    var tab = MainTab.bots
    var spacing = Spacing.space16
    let actions: BotScreenActions
    var trailingAction: (title: String, action: () -> Void)?
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        BottomNavigationScreen(tab: tab, onSelectTab: actions.onSelectMainTab) {
            BackTitleBar(title: title, onBack: actions.onBack, trailingAction: trailingAction)

            SettingScroll(spacing: spacing) {
                if let heading, let detail {
                    VStack(alignment: .leading, spacing: Spacing.space8) {
                        Text(heading)
                            .foregroundStyle(Color.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                            .typography(.setting)
                        Text(detail)
                            .foregroundStyle(Color.textSecondary)
                            .typography(.setting)
                    }
                    .padding(.bottom, Spacing.space12 + spacing)
                }
                content
            } footer: {
                footer
            }
        }
    }
}

/// 설정 글자 크기를 쓰는 스크롤 본문과 아래 고정 버튼.
struct SettingScroll<Content: View, Footer: View>: View {
    var spacing = Spacing.space16
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: spacing) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.space24)
                    .padding(.top, Spacing.space24)
                    .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)

            footer
                .padding(.horizontal, Spacing.space24)
                .padding(.vertical, Spacing.space16)
        }
        .environment(\.usesSettingTypography, true)
    }
}
