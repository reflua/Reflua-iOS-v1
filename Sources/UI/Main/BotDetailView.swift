import SwiftUI

struct BotRuntimeInfo {
    let runtime: String
    let lastRun: String
    let activity: String

    /// 시안에 있는 예시 값.
    static let sample = BotRuntimeInfo(
        runtime: "내장 JavaScript 엔진",
        lastRun: "오늘 10:42",
        activity: "12개 이벤트 처리 · 마지막 응답 방금 전"
    )
}

enum BotShortcut: String, CaseIterable, Identifiable {
    case editor = "코드 편집기"
    case console = "콘솔 및 로그"
    case packages = "패키지 관리"
    case settings = "봇 설정"
    case analytics = "분석"
    case more = "더 보기"

    var id: Self { self }
}

struct BotDetailView: View {
    let bot: Bot
    let info: BotRuntimeInfo
    let onSelectTab: (MainTab) -> Void
    let onChangeBot: () -> Void
    let onToggleRunning: () -> Void
    let onRestart: () -> Void
    let onOpenShortcut: (BotShortcut) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: Spacing.space8),
        GridItem(.flexible(), spacing: Spacing.space8),
    ]

    var body: some View {
        MainScreen(tab: .bots, onSelectTab: onSelectTab) {
            Button(action: onChangeBot) {
                Text("\(bot.name)  ▾")
                    .typography(.large)
                    .foregroundStyle(Color.textPrimary)
                    .frame(minHeight: 44, alignment: .top)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(bot.name), 봇 변경")
        } content: {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.space16) {
                    projectCard

                    HStack(spacing: Spacing.space8) {
                        Button(bot.isRunning ? "중지" : "실행", action: onToggleRunning)
                            .buttonStyle(.refluaPrimary)
                        Button("재시작", action: onRestart)
                            .buttonStyle(.refluaOutline)
                            .disabled(!bot.isRunning)
                    }

                    Text("바로가기")
                        .typography(.large)
                        .foregroundStyle(Color.textPrimary)
                        .accessibilityAddTraits(.isHeader)

                    LazyVGrid(columns: columns, spacing: Spacing.space16) {
                        ForEach(BotShortcut.allCases) { shortcut in
                            Button(shortcut.rawValue) { onOpenShortcut(shortcut) }
                                .buttonStyle(.refluaOutline)
                        }
                    }

                    if bot.isRunning {
                        runningCard
                    }
                }
                .padding(.horizontal, Spacing.space24)
                .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var projectCard: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            HStack(spacing: Spacing.space8) {
                Text(bot.name)
                    .typography(.large)
                    .foregroundStyle(Color.textPrimary)
                RefluaChip(title: bot.statusTitle, horizontalPadding: Spacing.space8)
            }
            if !bot.summary.isEmpty {
                Text(bot.summary)
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)
            }
            Rectangle()
                .fill(Color.borderDefault)
                .frame(height: 1)
            Text("실행 언어  \(bot.language.rawValue)\n런타임  \(info.runtime)\n최근 실행  \(info.lastRun)")
                .typography(.small)
                .foregroundStyle(Color.textSecondary)
        }
        .surfaceCard()
    }

    private var runningCard: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            Text("정상 실행 중")
                .foregroundStyle(Color.textPrimary)
                .typography(.small)
            Text(info.activity)
                .foregroundStyle(Color.textSecondary)
                .typography(.small)
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    BotDetailView(
        bot: Bot.samples[0],
        info: .sample,
        onSelectTab: { _ in },
        onChangeBot: {},
        onToggleRunning: {},
        onRestart: {},
        onOpenShortcut: { _ in }
    )
}
