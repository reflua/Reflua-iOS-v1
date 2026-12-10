import SwiftUI

struct HomeSummary {
    struct Worker {
        let status: String
        let detail: String
        let cpu: String
        let memory: String
        let lastSync: String
    }

    struct Activity {
        let title: String
        let events: [String]
    }

    let runningCount: Int
    let stoppedCount: Int
    let worker: Worker
    let activity: Activity

    var totalCount: Int { runningCount + stoppedCount }
}

extension HomeSummary {
    /// 시안에 있는 예시 값.
    static let sample = HomeSummary(
        runningCount: 1,
        stoppedCount: 2,
        worker: Worker(
            status: "연결됨",
            detail: "Reflua Worker 01 · 가상 기기 연결됨",
            cpu: "23%",
            memory: "84 / 256MB",
            lastSync: "방금 전"
        ),
        activity: Activity(
            title: "날씨 알림 봇이 실행됐어요",
            events: ["10:42 · 시작 완료", "10:40 · 메시지 이벤트 12건 처리", "10:32 · Worker 연결 완료"]
        )
    )
}

struct HomeView: View {
    let summary: HomeSummary
    let onSelectTab: (MainTab) -> Void
    let onOpenBots: () -> Void

    var body: some View {
        MainScreen(tab: .home, onSelectTab: onSelectTab) {
            MainTitle(title: "Reflua")
        } content: {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.space16) {
                    Text("봇과 연결 상태를 한눈에 확인하세요.")
                        .typography(.small)
                        .foregroundStyle(Color.textSecondary)

                    HStack(spacing: Spacing.space8) {
                        countCard(summary.totalCount, label: "전체 봇")
                        countCard(summary.runningCount, label: "실행 중")
                        countCard(summary.stoppedCount, label: "중지됨")
                    }

                    workerCard

                    HStack(spacing: Spacing.space8) {
                        Text("최근 활동")
                            .typography(.large)
                            .foregroundStyle(Color.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                        Text("오늘")
                            .typography(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }

                    activityCard

                    Button("내 봇 보기", action: onOpenBots)
                        .buttonStyle(.refluaPrimary)
                }
                .padding(.horizontal, Spacing.space24)
                .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private func countCard(_ count: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            Text(count, format: .number)
                .typography(.h3)
                .foregroundStyle(Color.textBrand)
            Text(label)
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .surfaceCard(horizontalPadding: Spacing.space8)
        .accessibilityElement(children: .combine)
    }

    private var workerCard: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            HStack(spacing: Spacing.space8) {
                Text("Worker")
                    .typography(.large)
                    .foregroundStyle(Color.textPrimary)
                RefluaChip(title: summary.worker.status, horizontalPadding: Spacing.space8)
            }
            Text(summary.worker.detail)
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
            HStack(spacing: Spacing.space24) {
                Text("CPU  \(summary.worker.cpu)")
                Text("메모리  \(summary.worker.memory)")
            }
            .typography(.small)
            .foregroundStyle(Color.textPrimary)
            Text("마지막 동기화 \(summary.worker.lastSync)")
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private var activityCard: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            Text(summary.activity.title)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
            Text(summary.activity.events.joined(separator: "\n"))
                .typography(.small)
                .foregroundStyle(Color.textSecondary)
        }
        .surfaceCard()
    }
}

#Preview {
    HomeView(summary: .sample, onSelectTab: { _ in }, onOpenBots: {})
}
