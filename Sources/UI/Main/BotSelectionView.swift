import SwiftUI

struct BotSelectionView: View {
    let bots: [Bot]
    let onSelectTab: (MainTab) -> Void
    let onSelect: (Bot) -> Void

    var body: some View {
        MainScreen(tab: .bots, onSelectTab: onSelectTab) {
            MainTitle(title: "봇 선택")
        } content: {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.space16) {
                    Text("작업할 봇을 선택하세요")
                        .typography(.h3)
                        .foregroundStyle(Color.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("선택한 프로젝트의 상세 화면으로 이동해요.")
                        .typography(.small)
                        .foregroundStyle(Color.textSecondary)

                    ForEach(bots) { bot in
                        Button {
                            onSelect(bot)
                        } label: {
                            BotCard(bot: bot)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Spacing.space24)
                .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

#Preview {
    BotSelectionView(bots: Bot.samples, onSelectTab: { _ in }, onSelect: { _ in })
}
