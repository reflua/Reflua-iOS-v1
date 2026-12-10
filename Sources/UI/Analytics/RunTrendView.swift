import SwiftUI

struct RunTrend {
    enum Period: String, CaseIterable {
        case day = "24시간"
        case week = "7일"
        case month = "30일"
    }

    struct Day: Identifiable {
        let name: String
        let eventCount: Int
        let errorCount: Int

        var id: String { name }
    }

    let days: [Day]
    let insight: String
    let insightDetail: String

    /// 시안에 있는 예시 값. 금요일 외의 이벤트 수는 막대 높이에서 어림했다.
    static let sample = RunTrend(
        days: [
            Day(name: "월", eventCount: 210, errorCount: 4),
            Day(name: "화", eventCount: 245, errorCount: 6),
            Day(name: "수", eventCount: 230, errorCount: 3),
            Day(name: "목", eventCount: 292, errorCount: 9),
            Day(name: "금", eventCount: 318, errorCount: 2),
            Day(name: "토", eventCount: 260, errorCount: 3),
            Day(name: "일", eventCount: 287, errorCount: 2)
        ],
        insight: "이번 주 이벤트가 12% 늘었어요",
        insightDetail: "목요일 오류 9건은 대부분 fetch timeout이에요."
    )
}

struct RunTrendView: View {
    let botName: String
    let trend: RunTrend
    @Binding var period: RunTrend.Period
    let actions: BotScreenActions
    var onSelectSection: (AnalyticsSection) -> Void = { _ in }

    var body: some View {
        AnalyticsScreen(
            botName: botName,
            section: .trend,
            actions: actions,
            onSelectSection: onSelectSection
        ) {
            PeriodPicker(options: RunTrend.Period.allCases, title: { $0.rawValue }, selection: $period)
            RunTrendChart(days: trend.days)

            VStack(alignment: .leading, spacing: Spacing.space8) {
                Text(trend.insight)
                    .typography(.setting)
                    .foregroundStyle(Color.bgBrand)
                Text(trend.insightDetail)
                    .typography(.setting)
                    .foregroundStyle(Color.textSecondary)
            }
            .padding(Spacing.space16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
        } footer: {
            EmptyView()
        }
    }
}

#Preview {
    @Previewable @State var period = RunTrend.Period.week
    RunTrendView(botName: "날씨 알림 봇", trend: .sample, period: $period, actions: BotScreenActions())
}
