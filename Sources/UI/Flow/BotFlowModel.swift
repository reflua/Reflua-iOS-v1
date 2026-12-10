import Observation
import SwiftUI

enum BotRoute: Hashable {
    case creation
    case selection
    case detail
    case workspace
    case files
    case fileImport
    case fileMove(ProjectFile)
    case setting(BotSettingItem)
    case packageInstall
    case simulator
    case simulationResult
}

/// 봇 탭의 이동 경로와 예시 데이터를 함께 관리한다.
@MainActor
@Observable
final class BotFlowModel {
    var path: [BotRoute] = []
    var botTab = BotTab.code
    var consoleSection = ConsoleSection.console
    var analyticsSection = AnalyticsSection.statistics
    var installation: PackageInstallation?

    private(set) var bots = Bot.samples
    private var selectedBotID = Bot.samples[0].id
    private var projects = Dictionary(uniqueKeysWithValues: Bot.samples.map { ($0.id, BotProject.sample) })

    var bot: Bot {
        get { bots.first { $0.id == selectedBotID } ?? Bot.samples[0] }
        set {
            guard let index = bots.firstIndex(where: { $0.id == newValue.id }) else { return }
            bots[index] = newValue
        }
    }

    var project: BotProject {
        get { projects[selectedBotID] ?? BotProject() }
        set { projects[selectedBotID] = newValue }
    }

    // MARK: - 이동

    func pop() {
        if !path.isEmpty { path.removeLast() }
    }

    func openDetail(_ bot: Bot) {
        select(bot)
        path = [.detail]
    }

    func openWorkspace(_ tab: BotTab) {
        botTab = tab
        path = [.detail, .workspace]
    }

    private func select(_ bot: Bot) {
        guard bot.id != selectedBotID else { return }
        selectedBotID = bot.id
        consoleSection = .console
        analyticsSection = .statistics
    }

    // MARK: - 봇

    func create(_ draft: BotDraft) {
        add(
            name: draft.name.trimmingCharacters(in: .whitespaces),
            summary: draft.summary,
            language: draft.language,
            project: BotProject()
        )
    }

    /// 코드 파일 하나로 봇을 만든다. 지원하지 않는 파일이면 false를 돌려준다.
    func importBot(from url: URL) -> Bool {
        guard let language = BotLanguage(fileExtension: url.pathExtension),
              let code = url.readImportedText() else { return false }
        var project = BotProject()
        if let file = project.addFile(named: url.lastPathComponent, code: code) {
            project.open(file)
        }
        add(
            name: url.deletingPathExtension().lastPathComponent,
            summary: "\(url.lastPathComponent)에서 가져왔어요",
            language: language,
            project: project
        )
        return true
    }

    private func add(name: String, summary: String, language: BotLanguage, project: BotProject) {
        let bot = Bot(
            id: UUID().uuidString,
            name: name,
            summary: summary,
            language: language,
            lastRun: "실행 기록 없음",
            isRunning: false
        )
        bots.append(bot)
        projects[bot.id] = project
        openDetail(bot)
    }

    func setAllRunning(_ isRunning: Bool) {
        bots.filter { $0.isRunning != isRunning }.forEach(toggleRunning)
    }

    func toggleRunning(_ bot: Bot) {
        guard let index = bots.firstIndex(where: { $0.id == bot.id }) else { return }
        bots[index].isRunning.toggle()
        projects[bot.id]?.appendLog(bots[index].isRunning ? "봇을 시작했어요" : "봇을 멈췄어요")
    }

    /// 기록이 없는 화면의 실행 버튼. 이미 실행 중이면 다시 시작한다.
    func run() {
        bot.isRunning = true
        project.appendLog("봇을 시작했어요")
    }

    // MARK: - 패키지

    func update(_ packages: [BotPackage]) {
        let names = Set(packages.map(\.name))
        project.packages = project.packages.map { package in
            guard names.contains(package.name), let newVersion = package.newVersion else { return package }
            return BotPackage(name: package.name, version: newVersion)
        }
    }

    /// 실제로 내려받지 않고 설치 진행 화면만 재현한다.
    func install(_ package: PackageSearchResult) {
        guard installation == nil else { return }
        let botID = selectedBotID
        installation = PackageInstallation(
            name: package.name,
            version: package.version,
            progress: 0,
            logs: ["resolving \(package.name)@\(package.version)", "fetching 1 package", "linking dependencies…"]
        )
        Task {
            for step in 1...10 {
                try? await Task.sleep(for: .milliseconds(300))
                installation?.progress = Double(step) / 10
            }
            projects[botID]?.packages.removeAll { $0.name == package.name }
            projects[botID]?.packages.append(BotPackage(name: package.name, version: package.version))
            installation = nil
        }
    }
}
