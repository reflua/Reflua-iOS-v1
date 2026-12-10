import SwiftUI

/// Worker 연결 상태 화면. 아직 시안이 없어 홈 화면의 카드 모양을 따른다.
struct WorkerView: View {
    let worker: HomeSummary.Worker
    let runningBots: [Bot]
    let isReconnecting: Bool
    let onSelectTab: (MainTab) -> Void
    let onOpenBot: (Bot) -> Void
    let onReconnect: () -> Void

    var body: some View {
        MainScreen(tab: .worker, onSelectTab: onSelectTab) {
            MainTitle(title: "Worker")
        } content: {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.space16) {
                    Text("봇을 실행하는 Worker의 상태를 확인하세요.")
                        .typography(.small)
                        .foregroundStyle(Color.textSecondary)

                    statusCard

                    HStack(spacing: Spacing.space8) {
                        MetricCard(title: "CPU", value: worker.cpu)
                        MetricCard(title: "메모리", value: worker.memory)
                    }

                    Text("실행 중인 봇 \(runningBots.count)개")
                        .typography(.large)
                        .foregroundStyle(Color.textPrimary)
                        .accessibilityAddTraits(.isHeader)

                    if runningBots.isEmpty {
                        InfoCard(title: "실행 중인 봇이 없어요", detail: "봇을 실행하면 여기에 표시돼요.")
                    }
                    ForEach(runningBots) { bot in
                        BotCard(bot: bot) {
                            Button("상세 보기") { onOpenBot(bot) }
                                .buttonStyle(.refluaOutline)
                        }
                    }

                    Button(isReconnecting ? "연결하는 중" : "다시 연결", action: onReconnect)
                        .buttonStyle(.refluaPrimary)
                        .disabled(isReconnecting)
                }
                .padding(.horizontal, Spacing.space24)
                .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            HStack(spacing: Spacing.space8) {
                Text("연결 상태")
                    .typography(.large)
                    .foregroundStyle(Color.textPrimary)
                RefluaChip(
                    title: isReconnecting ? "연결 중" : worker.status,
                    isHighlighted: !isReconnecting,
                    horizontalPadding: Spacing.space8
                )
            }
            Text(worker.detail)
                .typography(.small)
                .foregroundStyle(Color.textSecondary)
            Text("마지막 동기화 \(worker.lastSync)")
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    WorkerView(
        worker: HomeSummary.sample.worker,
        runningBots: Bot.samples.filter(\.isRunning),
        isReconnecting: false,
        onSelectTab: { _ in },
        onOpenBot: { _ in },
        onReconnect: {}
    )
}
