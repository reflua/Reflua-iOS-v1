import SwiftUI

struct RunStatistics {
    enum Period: String, CaseIterable {
        case today = "오늘"
        case week = "7일"
        case month = "30일"
    }

    struct Metric: Identifiable {
        enum Tone {
            case positive
            case negative
            case neutral
        }

        let title: String
        let value: String
        let note: String
        var valueTone = Tone.neutral
        var noteTone = Tone.positive

        var id: String { title }
    }

    let metrics: [Metric]
    let events: [UsageItem]

    /// 시안에 있는 예시 값.
    static let sample = RunStatistics(
        metrics: [
            Metric(title: "처리한 이벤트", value: "1,842", note: "▲ 12% 지난주 대비"),
            Metric(title: "성공률", value: "98.4%", note: "▲ 0.6%p"),
            Metric(title: "평균 처리 시간", value: "64ms", note: "▼ 8ms 빨라짐"),
            Metric(title: "오류", value: "29건", note: "TypeError 18건", valueTone: .negative, noteTone: .neutral)
        ],
        events: [
            UsageItem(name: "message", value: "1,548건", ratio: 1548.0 / 1842),
            UsageItem(name: "join", value: "184건", ratio: 184.0 / 1842),
            UsageItem(name: "leave", value: "92건", ratio: 92.0 / 1842),
            UsageItem(name: "delete", value: "18건", ratio: 18.0 / 1842)
        ]
    )
}

struct RunStatisticsView: View {
    let botName: String
    /// 아직 처리한 이벤트가 없으면 `nil`이다.
    let statistics: RunStatistics?
    @Binding var period: RunStatistics.Period
    let actions: BotScreenActions
    var onSelectSection: (AnalyticsSection) -> Void = { _ in }
    var onRun: () -> Void = {}

    var body: some View {
        AnalyticsScreen(
            botName: botName,
            section: .statistics,
            actions: actions,
            onSelectSection: onSelectSection
        ) {
            if let statistics {
                PeriodPicker(options: RunStatistics.Period.allCases, title: { $0.rawValue }, selection: $period)
                metricGrid(statistics.metrics)
                UsageCard(title: "이벤트 종류별", items: statistics.events)
            } else {
                emptyCard
            }
        } footer: {
            if statistics == nil {
                Button("봇 실행하기", action: onRun)
                    .buttonStyle(.refluaPrimary)
            }
        }
    }

    private func metricGrid(_ metrics: [RunStatistics.Metric]) -> some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.space8), count: 2),
            spacing: Spacing.space16
        ) {
            ForEach(metrics) { metric in
                VStack(alignment: .leading, spacing: Spacing.space4) {
                    Text(metric.title)
                        .typography(.setting)
                        .foregroundStyle(Color.textTertiary)
                    Text(metric.value)
                        .typography(.setting)
                        .foregroundStyle(metric.valueTone == .neutral ? Color.textPrimary : color(metric.valueTone))
                    Text(metric.note)
                        .typography(.setting)
                        .foregroundStyle(color(metric.noteTone))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(Spacing.space16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func color(_ tone: RunStatistics.Metric.Tone) -> Color {
        switch tone {
        case .positive: .statusSuccess
        case .negative: .statusError
        case .neutral: .textTertiary
        }
    }

    private var emptyCard: some View {
        VStack(spacing: Spacing.space8) {
            Image(.chart)
                .accessibilityHidden(true)
            Text("아직 분석할 데이터가 없어요")
                .typography(.setting)
                .foregroundStyle(Color.textPrimary)
            Text("봇이 이벤트를 처리하면 통계가 쌓여요.")
                .typography(.setting)
                .foregroundStyle(Color.textTertiary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Spacing.space24)
        .padding(.vertical, 56)
        .frame(maxWidth: .infinity)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview("통계") {
    @Previewable @State var period = RunStatistics.Period.week
    RunStatisticsView(botName: "날씨 알림 봇", statistics: .sample, period: $period, actions: BotScreenActions())
}

#Preview("데이터 없음") {
    RunStatisticsView(
        botName: "날씨 알림 봇",
        statistics: nil,
        period: .constant(.week),
        actions: BotScreenActions()
    )
}
