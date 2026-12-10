import SwiftUI

struct BotCard<Actions: View>: View {
    let bot: Bot
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            VStack(alignment: .leading, spacing: Spacing.space8) {
                HStack(spacing: Spacing.space8) {
                    Text(bot.name)
                        .typography(.body2)
                        .foregroundStyle(Color.textPrimary)
                    RefluaChip(title: bot.statusTitle, horizontalPadding: Spacing.space8)
                }
                Text(bot.summary)
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)
                Text("\(bot.language.rawValue) · 최근 실행 \(bot.lastRun)")
                    .typography(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
            .multilineTextAlignment(.leading)
            .accessibilityElement(children: .combine)

            actions
        }
        .surfaceCard()
    }
}

extension BotCard where Actions == EmptyView {
    init(bot: Bot) {
        self.init(bot: bot) { EmptyView() }
    }
}

#Preview {
    BotCard(bot: Bot.samples[0])
        .padding(Spacing.space24)
}
