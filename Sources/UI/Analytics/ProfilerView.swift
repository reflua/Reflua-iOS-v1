import SwiftUI

struct BotProfileReport {
    struct Latency: Identifiable {
        let name: String
        let value: String
        var isSlow = false

        var id: String { name }
    }

    struct SlowFunction: Identifiable {
        let name: String
        let duration: String

        var id: String { name }
    }

    let range: String
    let latencies: [Latency]
    let resources: [UsageItem]
    let slowFunctions: [SlowFunction]

    /// 시안에 있는 예시 값.
    static let sample = BotProfileReport(
        range: "최근 1시간",
        latencies: [
            Latency(name: "p50", value: "42ms"),
            Latency(name: "p95", value: "180ms"),
            Latency(name: "p99", value: "420ms", isSlow: true)
        ],
        resources: [
            UsageItem(name: "CPU", value: "23%", ratio: 0.23),
            UsageItem(name: "메모리", value: "42.1MB / 128MB", ratio: 42.1 / 128),
            UsageItem(name: "네트워크", value: "1.2MB/분", ratio: 0.12)
        ],
        slowFunctions: [
            SlowFunction(name: "fetchWeather()", duration: "162ms"),
            SlowFunction(name: "onMessage()", duration: "180ms"),
            SlowFunction(name: "formatReply()", duration: "9ms")
        ]
    )
}

struct ProfilerView: View {
    let botName: String
    let report: BotProfileReport
    let actions: BotScreenActions
    var onSelectSection: (AnalyticsSection) -> Void = { _ in }

    var body: some View {
        AnalyticsScreen(
            botName: botName,
            section: .profiler,
            actions: actions,
            onSelectSection: onSelectSection
        ) {
            latencyCard
            UsageCard(title: "자원 사용", items: report.resources)
            slowFunctionCard
        } footer: {
            EmptyView()
        }
    }

    private var latencyCard: some View {
        VStack(spacing: Spacing.space12) {
            HStack(spacing: Spacing.space8) {
                SettingLabel(title: "이벤트 처리 지연")
                Text(report.range)
                    .typography(.setting)
                    .foregroundStyle(Color.textTertiary)
            }
            HStack(spacing: Spacing.space8) {
                ForEach(report.latencies) { latency in
                    VStack(alignment: .leading, spacing: Spacing.space4) {
                        Text(latency.name)
                            .typography(.setting)
                            .foregroundStyle(Color.textTertiary)
                        Text(latency.value)
                            .typography(.setting)
                            .foregroundStyle(latency.isSlow ? Color.statusError : Color.textPrimary)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(Spacing.space12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.bgSurface, in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(20)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
    }

    private var slowFunctionCard: some View {
        VStack(spacing: 0) {
            SettingLabel(title: "느린 함수")
            SettingList(items: report.slowFunctions) { function in
                HStack(spacing: Spacing.space8) {
                    SettingLabel(title: function.name)
                    Text(function.duration)
                        .typography(.setting)
                        .foregroundStyle(Color.textPrimary)
                }
                .padding(.vertical, Spacing.space12)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, Spacing.space16)
        .padding(.bottom, Spacing.space8)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
    }
}

#Preview {
    ProfilerView(botName: "날씨 알림 봇", report: .sample, actions: BotScreenActions())
}
