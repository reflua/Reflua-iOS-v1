import SwiftUI

/// 봇 목록에서 시작하는 화면 이동.
struct BotFlowView: View {
    @Bindable var model: BotFlowModel
    let defaultLanguage: BotLanguage
    let onSelectTab: (MainTab) -> Void

    @State private var isListMenuPresented = false
    @State private var isBotImporterPresented = false
    @State private var isBotImportFailed = false
    @State private var isMorePresented = false
    @State private var menuFile: ProjectFile?
    @State private var deletingFile: ProjectFile?
    @State private var creation: FileCreationTarget?
    @State private var isImportFailed = false

    private struct FileCreationTarget: Identifiable {
        let folder: ProjectFile?
        var id: String { folder?.id ?? "" }
    }

    var body: some View {
        NavigationStack(path: $model.path) {
            BotListView(
                bots: model.bots,
                onSelectTab: onSelectTab,
                onMore: { isListMenuPresented = true },
                onOpen: { model.openDetail($0) },
                onToggleRunning: { model.toggleRunning($0) },
                onCreate: { model.path.append(.creation) },
                onImport: { isBotImporterPresented = true }
            )
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog("더보기", isPresented: $isListMenuPresented) {
                Button("모두 실행") { model.setAllRunning(true) }
                    .disabled(model.bots.allSatisfy(\.isRunning))
                Button("모두 중지") { model.setAllRunning(false) }
                    .disabled(!model.bots.contains(where: \.isRunning))
            }
            .fileImporter(isPresented: $isBotImporterPresented, allowedContentTypes: [.item]) { result in
                guard case .success(let url) = result else { return }
                isBotImportFailed = !model.importBot(from: url)
            }
            .alert("봇을 가져오지 못했어요", isPresented: $isBotImportFailed) {
                Button("확인") {}
            } message: {
                Text("JavaScript, TypeScript, Python 파일을 선택해 주세요.")
            }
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
            .alert("파일을 가져오지 못했어요", isPresented: $isImportFailed) {
                Button("확인") {}
            } message: {
                Text("같은 이름의 파일이 있거나 텍스트 파일이 아니에요.")
            }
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
            onCreate: { creation = FileCreationTarget(folder: nil) },
            onImport: { model.path.append(.fileImport) },
            onOpen: { file in
                model.project.open(file)
                model.openWorkspace(.code)
            },
            onShowMenu: { menuFile = $0 }
        )
        .confirmationDialog(
            menuFile?.name ?? "",
            isPresented: isPresented($menuFile),
            titleVisibility: .visible,
            presenting: menuFile
        ) { file in
            if file.isFolder {
                Button("이 폴더에 새로 만들기") { creation = FileCreationTarget(folder: file) }
            } else {
                Button("다른 폴더로 이동") { model.path.append(.fileMove(file)) }
            }
            Button("삭제", role: .destructive) { deletingFile = file }
        }
        .alert(
            "\(deletingFile?.name ?? "") 항목을 삭제할까요?",
            isPresented: isPresented($deletingFile),
            presenting: deletingFile
        ) { file in
            Button("취소", role: .cancel) {}
            Button("삭제", role: .destructive) { model.project.delete(file) }
        } message: { file in
            Text(file.isFolder ? "폴더 안의 파일도 함께 삭제돼요." : "삭제한 파일은 되돌릴 수 없어요.")
        }
        .sheet(item: $creation) { target in
            FileCreationSheet(
                folder: target.folder,
                isNameTaken: { name in model.project.items(in: target.folder).contains { $0.name == name } },
                onCreate: { name, kind in
                    creation = nil
                    create(name, kind: kind, in: target.folder)
                }
            )
        }
    }

    private func isPresented(_ item: Binding<ProjectFile?>) -> Binding<Bool> {
        Binding(get: { item.wrappedValue != nil }, set: { if !$0 { item.wrappedValue = nil } })
    }

    /// 새 파일은 바로 편집기에서 연다.
    private func create(_ name: String, kind: FileCreationSheet.Kind, in folder: ProjectFile?) {
        switch kind {
        case .file:
            guard let file = model.project.addFile(named: name, to: folder) else { return }
            model.project.open(file)
            model.openWorkspace(.code)
        case .folder:
            model.project.addFolder(named: name, to: folder)
        }
    }

    private func fileMove(_ file: ProjectFile) -> some View {
        FileMoveView(
            botName: model.bot.name,
            file: file,
            currentFolder: file.id.split(separator: "/").dropLast().joined(separator: " / "),
            folders: model.project.files.filter(\.isFolder),
            actions: actions,
            onOpenFolder: { folder in
                model.project.move(file, to: folder)
                model.pop()
            },
            onCancel: { model.pop() }
        )
    }

    private func importFile(_ result: Result<URL, any Error>) {
        guard case .success(let url) = result else { return }
        guard let code = url.readImportedText(),
              model.project.addFile(named: url.lastPathComponent, code: code) != nil else {
            isImportFailed = true
            return
        }
        model.pop()
    }
}

extension URL {
    /// 파일 앱에서 고른 텍스트 파일을 읽는다.
    func readImportedText() -> String? {
        let isAccessing = startAccessingSecurityScopedResource()
        defer { if isAccessing { stopAccessingSecurityScopedResource() } }
        return try? String(contentsOf: self, encoding: .utf8)
    }
}
