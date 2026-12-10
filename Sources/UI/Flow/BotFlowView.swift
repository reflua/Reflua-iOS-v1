import SwiftUI

/// 봇 목록에서 시작하는 화면 이동.
struct BotFlowView: View {
    @Bindable var model: BotFlowModel
    let defaultLanguage: BotLanguage
    let onSelectTab: (MainTab) -> Void

    @State private var isMorePresented = false
    @State private var menuFile: ProjectFile?

    var body: some View {
        NavigationStack(path: $model.path) {
            BotListView(
                bots: model.bots,
                onSelectTab: onSelectTab,
                onMore: {},
                onOpen: { model.openDetail($0) },
                onToggleRunning: { model.toggleRunning($0) },
                onCreate: { model.path.append(.creation) },
                onImport: {}
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: BotRoute.self) { route in
                destination(route)
                    .toolbar(.hidden, for: .navigationBar)
            }
        }
    }

    private var actions: BotScreenActions {
        BotScreenActions(
            onBack: { model.pop() },
            onSelectBotTab: { model.openWorkspace($0) },
            onSelectMainTab: onSelectTab
        )
    }

    @ViewBuilder
    private func destination(_ route: BotRoute) -> some View {
        switch route {
        case .creation:
            BotCreationView(
                defaultLanguage: defaultLanguage,
                onSelectTab: onSelectTab,
                onCreate: { model.create($0) },
                onCancel: { model.pop() }
            )
        case .selection:
            BotSelectionView(bots: model.bots, onSelectTab: onSelectTab) { model.openDetail($0) }
        case .detail:
            detail
        case .workspace:
            BotWorkspaceView(model: model, actions: actions)
        case .files:
            files
        case .fileImport:
            FileImportView(
                botName: model.bot.name,
                destination: "프로젝트",
                actions: actions,
                onPick: importFile,
                onCancel: { model.pop() }
            )
        case .fileMove(let file):
            fileMove(file)
        case .setting(let item):
            BotSettingDestination(item: item, model: model, actions: actions)
        case .packageInstall:
            PackageInstallFlowView(model: model, actions: actions)
        case .simulator:
            EventSimulatorView(event: .sample, rooms: ChatRoom.samples.map(\.name), actions: actions) { _ in
                model.path.append(.simulationResult)
            }
        case .simulationResult:
            SimulationResultView(
                result: .sample,
                actions: actions,
                onRunAgain: { model.pop() },
                onOpenConsole: {
                    model.consoleSection = .console
                    model.openWorkspace(.console)
                }
            )
        }
    }

    private var detail: some View {
        BotDetailView(
            bot: model.bot,
            info: BotRuntimeInfo(
                runtime: "내장 \(model.bot.language.rawValue) 엔진",
                lastRun: model.project.statistics == nil ? model.bot.lastRun : BotRuntimeInfo.sample.lastRun,
                activity: model.project.statistics == nil ? "처리한 이벤트 없음" : BotRuntimeInfo.sample.activity
            ),
            onSelectTab: onSelectTab,
            onChangeBot: { model.path.append(.selection) },
            onToggleRunning: { model.toggleRunning(model.bot) },
            onRestart: { model.run() },
            onOpenShortcut: openShortcut
        )
        .confirmationDialog("더 보기", isPresented: $isMorePresented) {
            Button("이벤트 시뮬레이터") { model.path.append(.simulator) }
            Button("파일 탐색기") { model.path.append(.files) }
        }
    }

    private func openShortcut(_ shortcut: BotShortcut) {
        switch shortcut {
        case .editor: model.openWorkspace(.code)
        case .console: model.openWorkspace(.console)
        case .packages: model.openWorkspace(.packages)
        case .settings: model.openWorkspace(.settings)
        case .analytics: model.openWorkspace(.analytics)
        case .more: isMorePresented = true
        }
    }

    // MARK: - 파일

    private var files: some View {
        FileExplorerView(
            botName: model.bot.name,
            files: model.project.files,
            actions: actions,
            onCreate: {},
            onImport: { model.path.append(.fileImport) },
            onOpen: { file in
                model.project.open(file)
                model.openWorkspace(.code)
            },
            onShowMenu: { file in
                if !file.isFolder { menuFile = file }
            }
        )
        .confirmationDialog(
            menuFile?.name ?? "",
            isPresented: Binding(get: { menuFile != nil }, set: { if !$0 { menuFile = nil } }),
            titleVisibility: .visible,
            presenting: menuFile
        ) { file in
            Button("다른 폴더로 이동") { model.path.append(.fileMove(file)) }
        }
    }

    private func fileMove(_ file: ProjectFile) -> some View {
        FileMoveView(
            botName: model.bot.name,
            file: file,
            currentFolder: file.id.contains("/") ? String(file.id.prefix { $0 != "/" }) : "",
            folders: model.project.files.filter(\.isFolder),
            actions: actions,
            onOpenFolder: { folder in
                model.project.move(file, to: folder)
                model.pop()
            },
            onShowMenu: { _ in },
            onCancel: { model.pop() }
        )
    }

    private func importFile(_ result: Result<URL, any Error>) {
        guard case .success(let url) = result else { return }
        let name = url.lastPathComponent
        if !model.project.files.contains(where: { $0.id == name }) {
            model.project.files.append(ProjectFile(id: name, name: name, detail: "가져온 파일"))
        }
        model.pop()
    }
}
