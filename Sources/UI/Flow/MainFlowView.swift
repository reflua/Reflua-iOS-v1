import SwiftUI

/// 로그인 뒤의 하단 탭 이동.
struct MainFlowView: View {
    @State private var tab = MainTab.home
    @State private var model = BotFlowModel()
    @State private var environment = RuntimeEnvironment.sample
    @State private var isLanguagePresented = false
    @State private var isReconnecting = false

    var body: some View {
        switch tab {
        case .home:
            HomeView(summary: summary, onSelectTab: select) {
                model.path = []
                tab = .bots
            }
        case .worker:
            WorkerView(
                worker: summary.worker,
                runningBots: model.bots.filter(\.isRunning),
                isReconnecting: isReconnecting,
                onSelectTab: select,
                onOpenBot: { bot in
                    model.openDetail(bot)
                    tab = .bots
                },
                onReconnect: reconnect
            )
        case .bots:
            BotFlowView(model: model, defaultLanguage: environment.defaultLanguage, onSelectTab: select)
        case .settings:
            RuntimeEnvironmentView(
                environment: environment,
                actions: BotScreenActions(onBack: { tab = .home }, onSelectMainTab: select)
            ) {
                isLanguagePresented = true
            }
            .confirmationDialog(
                "새 프로젝트 기본 런타임",
                isPresented: $isLanguagePresented,
                titleVisibility: .visible
            ) {
                ForEach(BotLanguage.allCases) { language in
                    Button(language.rawValue) { environment.defaultLanguage = language }
                }
            }
        }
    }

    private var summary: HomeSummary {
        let runningCount = model.bots.filter(\.isRunning).count
        return HomeSummary(
            runningCount: runningCount,
            stoppedCount: model.bots.count - runningCount,
            worker: HomeSummary.sample.worker,
            activity: HomeSummary.sample.activity
        )
    }

    /// 다른 탭에서 돌아오면 보던 화면을 이어서 보여 주고, 봇 탭을 다시 누르면 목록으로 돌아간다.
    private func select(_ newTab: MainTab) {
        if newTab == .bots, tab == .bots { model.path = [] }
        tab = newTab
    }

    /// 서버를 연결하기 전까지 다시 연결하는 모습만 재현한다.
    private func reconnect() {
        isReconnecting = true
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            isReconnecting = false
        }
    }
}

#Preview {
    MainFlowView()
}
