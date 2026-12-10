import SwiftUI

struct BotListView: View {
    let bots: [Bot]
    let onSelectTab: (MainTab) -> Void
    let onMore: () -> Void
    let onOpen: (Bot) -> Void
    let onToggleRunning: (Bot) -> Void
    let onCreate: () -> Void
    let onImport: () -> Void

    @State private var query = ""

    private var filteredBots: [Bot] {
        let keyword = query.trimmingCharacters(in: .whitespaces)
        return keyword.isEmpty ? bots : bots.filter { $0.name.localizedStandardContains(keyword) }
    }

    var body: some View {
        MainScreen(tab: .bots, onSelectTab: onSelectTab) {
            HStack {
                MainTitle(title: "내 봇")
                Spacer()
                moreButton
            }
        } content: {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                CompactTextField(label: "봇 검색", placeholder: "프로젝트 이름으로 검색", text: $query)
                    .autocorrectionDisabled()
                    .submitLabel(.search)

                Text("봇 \(filteredBots.count)개")
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)

                ScrollView {
                    LazyVStack(spacing: Spacing.space16) {
                        ForEach(filteredBots) { bot in
                            BotCard(bot: bot) {
                                HStack(spacing: Spacing.space8) {
                                    Button("상세 보기") { onOpen(bot) }
                                        .buttonStyle(.refluaOutline)
                                    Button(bot.isRunning ? "중지" : "실행") { onToggleRunning(bot) }
                                        .buttonStyle(.refluaPrimary)
                                }
                            }
                        }
                    }
                }
                .scrollDismissesKeyboard(.immediately)

                HStack(spacing: Spacing.space8) {
                    Button("새 봇 만들기", action: onCreate)
                        .buttonStyle(.refluaPrimary)
                    Button("가져오기", action: onImport)
                        .buttonStyle(.refluaOutline)
                }
            }
            .padding(.horizontal, Spacing.space24)
            .padding(.bottom, Spacing.space16)
        }
    }

    private var moreButton: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.radius8)

        return Button(action: onMore) {
            Text("더보기")
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
                .padding(.horizontal, Spacing.space16)
                .padding(.vertical, 9)
                .background(Color.bgSurface, in: shape)
                .overlay { shape.strokeBorder(Color.borderStrong) }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    BotListView(
        bots: Bot.samples,
        onSelectTab: { _ in },
        onMore: {},
        onOpen: { _ in },
        onToggleRunning: { _ in },
        onCreate: {},
        onImport: {}
    )
}
