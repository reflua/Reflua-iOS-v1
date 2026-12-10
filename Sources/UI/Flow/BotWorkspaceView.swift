import SwiftUI

/// 코드, 콘솔, 패키지, 설정, 분석 탭을 오가는 봇 작업 화면.
struct BotWorkspaceView: View {
    @Bindable var model: BotFlowModel
    let actions: BotScreenActions

    @State private var selectedErrorID: BotError.ID?
    @State private var statisticsPeriod = RunStatistics.Period.week
    @State private var trendPeriod = RunTrend.Period.week

    var body: some View {
        switch model.botTab {
        case .code:
            CodeEditorView(
                botName: model.bot.name,
                documents: $model.project.documents,
                selectedID: $model.project.selectedDocumentID,
                actions: actions,
                onOpenFiles: { model.path.append(.files) },
                onSave: { model.project.savedCode[$0.path] = $0.code },
                onOpenSimulator: { model.path.append(.simulator) }
            )
        case .console:
            console
        case .packages:
            PackageListView(
                botName: model.bot.name,
                registry: model.bot.language == .python ? .pypi : .npm,
                packages: model.project.packages,
                actions: actions,
                onUpdate: { model.update($0) },
                onDelete: { package in model.project.packages.removeAll { $0.id == package.id } },
                onInstall: { model.path.append(.packageInstall) }
            )
        case .settings:
            BotSettingsView(
                botName: model.bot.name,
                summary: model.project.settingsSummary(language: model.bot.language),
                isAutoStartOn: $model.project.isAutoStartOn,
                actions: actions
            ) { item in
                model.path.append(.setting(item))
            }
        case .analytics:
            analytics
        }
    }

    @ViewBuilder
    private var console: some View {
        switch model.consoleSection {
        case .console:
            ConsoleView(
                botName: model.bot.name,
                entries: model.project.logs,
                isRunning: model.bot.isRunning,
                actions: actions,
                onSelectSection: { model.consoleSection = $0 },
                recordCount: model.project.recordCount,
                exportText: { model.project.exportedRecords },
                onReset: { model.project.clearRecords() },
                onRun: { model.run() }
            )
        case .events:
            EventLogView(
                botName: model.bot.name,
                summary: model.project.eventSummary,
                events: model.project.events,
                actions: actions,
                onSelectSection: { model.consoleSection = $0 }
            )
        case .errors:
            let errors = model.project.errors
            let selected = errors.first { $0.id == selectedErrorID } ?? errors.first

            ErrorLogView(
                botName: model.bot.name,
                error: selected,
                previousErrors: errors.filter { $0.id != selected?.id },
                actions: actions,
                onSelectSection: { model.consoleSection = $0 },
                onSelectError: { selectedErrorID = $0.id },
                onOpenLocation: { _ in model.botTab = .code }
            )
        }
    }

    @ViewBuilder
    private var analytics: some View {
        if let statistics = model.project.statistics {
            switch model.analyticsSection {
            case .statistics:
                statisticsView(statistics)
            case .profiler:
                ProfilerView(
                    botName: model.bot.name,
                    report: .sample,
                    actions: actions,
                    onSelectSection: { model.analyticsSection = $0 }
                )
            case .trend:
                RunTrendView(
                    botName: model.bot.name,
                    trend: .sample,
                    period: $trendPeriod,
                    actions: actions,
                    onSelectSection: { model.analyticsSection = $0 }
                )
            }
        } else {
            statisticsView(nil)
        }
    }

    private func statisticsView(_ statistics: RunStatistics?) -> some View {
        RunStatisticsView(
            botName: model.bot.name,
            statistics: statistics,
            period: $statisticsPeriod,
            actions: actions,
            onSelectSection: { model.analyticsSection = $0 },
            onRun: {
                model.run()
                model.consoleSection = .console
                model.botTab = .console
            }
        )
    }
}
