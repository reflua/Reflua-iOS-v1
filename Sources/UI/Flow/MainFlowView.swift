import SwiftUI

/// 로그인 뒤의 하단 탭 이동.
struct MainFlowView: View {
    @State private var tab = MainTab.home
    @State private var model = BotFlowModel()
    @State private var environment = RuntimeEnvironment.sample
    @State private var isLanguagePresented = false

    var body: some View {
        switch tab {
        case .home, .worker:
            HomeView(summary: summary, onSelectTab: select)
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

    private func select(_ newTab: MainTab) {
        // Worker 화면은 아직 시안이 없어 이동하지 않는다.
        guard newTab != .worker else { return }
        if newTab == .bots { model.path = [] }
        tab = newTab
    }
}

#Preview {
    MainFlowView()
}
