import Foundation

/// 봇 하나의 화면에 필요한 값 모음. 서버를 연결하기 전까지 앱을 켠 동안만 유지된다.
struct BotProject {
    var files: [ProjectFile] = []
    var documents: [EditorDocument] = []
    var selectedDocumentID: EditorDocument.ID?
    /// 저장한 파일 내용. 탭을 닫았다가 다시 열 때 쓴다.
    var savedCode: [ProjectFile.ID: String] = [:]
    var logs: [LogEntry] = []
    var events: [BotEvent] = []
    var eventSummary = EventSummary(received: 0, handled: 0, failed: 0)
    var errors: [BotError] = []
    var packages: [BotPackage] = []
    var isAutoStartOn = false
    var limits = ExecutionLimits()
    var eventFilter = EventFilter(roomScope: .all)
    var userFilterMode = UserFilterMode.everyone
    var allowedUsers: [FilteredUser] = []
    var blockedUsers: [FilteredUser] = []
    var variables: [EnvironmentVariable] = []
    var statistics: RunStatistics?

    static let sample = BotProject(
        files: ProjectFile.samples,
        documents: EditorDocument.samples(),
        selectedDocumentID: EditorDocument.samples().first?.id,
        logs: LogEntry.samples,
        events: BotEvent.samples,
        eventSummary: .sample,
        errors: [.sample] + BotError.previousSamples,
        packages: BotPackage.samples,
        isAutoStartOn: true,
        eventFilter: .sample,
        userFilterMode: .blockList,
        blockedUsers: FilteredUser.blockedSamples,
        variables: EnvironmentVariable.samples,
        statistics: .sample
    )
}

extension BotProject {
    func settingsSummary(language: BotLanguage) -> BotSettingsSummary {
        let rooms = eventFilter.roomScope == .all ? "모든 방" : "\(eventFilter.roomIDs.count)개 방"
        let users = switch userFilterMode {
        case .everyone: "모두"
        case .allowList: "허용 \(allowedUsers.count)명"
        case .blockList: "차단 \(blockedUsers.count)명"
        }

        return BotSettingsSummary(
            runtime: language.rawValue,
            restart: limits.isAutoRestartOn ? "최대 \(limits.maxRetries)회" : "사용 안 함",
            limits: "\(limits.cpuSeconds)초 · \(limits.memoryMegabytes)MB",
            eventFilter: "\(eventFilter.events.count)종 · \(rooms)",
            userFilter: users,
            environment: "\(variables.count)개"
        )
    }

    /// 이미 열린 파일이면 그 탭을 고르고, 아니면 새 탭으로 연다.
    mutating func open(_ file: ProjectFile) {
        if !documents.contains(where: { $0.id == file.id }) {
            let sample = EditorDocument.samples().first { $0.path == file.id }
            let language = file.detail.components(separatedBy: " · ").first ?? ""
            documents.append(EditorDocument(
                path: file.id,
                language: sample?.language ?? language,
                code: savedCode[file.id] ?? sample?.code ?? ""
            ))
        }
        selectedDocumentID = file.id
    }

    mutating func appendLog(_ message: String) {
        let time = Date.now.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).second(.twoDigits)
            .locale(Locale(identifier: "en_GB")))
        logs.append(LogEntry(id: (logs.last?.id ?? -1) + 1, time: time, level: .info, message: message))
    }
}

extension BotProject {
    /// 같은 이름의 파일이 있는 폴더로는 옮기지 않는다.
    mutating func move(_ file: ProjectFile, to folder: ProjectFile) {
        let newID = "\(folder.id)/\(file.name)"
        guard let index = files.firstIndex(where: { $0.id == folder.id }),
              files[index].children?.contains(where: { $0.id == newID }) == false else { return }

        files = Self.removing(file.id, from: files)
        guard let destination = files.firstIndex(where: { $0.id == folder.id }) else { return }
        files[destination].children?.append(ProjectFile(id: newID, name: file.name, detail: file.detail))

        savedCode[newID] = savedCode.removeValue(forKey: file.id)
            ?? EditorDocument.samples().first { $0.path == file.id }?.code
        documents = documents.map { document in
            guard document.path == file.id else { return document }
            return EditorDocument(
                path: newID,
                language: document.language,
                code: document.code,
                isModified: document.isModified
            )
        }
        if selectedDocumentID == file.id { selectedDocumentID = newID }
    }

    private static func removing(_ id: ProjectFile.ID, from files: [ProjectFile]) -> [ProjectFile] {
        files.filter { $0.id != id }.map { file in
            var file = file
            file.children = file.children.map { removing(id, from: $0) }
            return file
        }
    }
}
