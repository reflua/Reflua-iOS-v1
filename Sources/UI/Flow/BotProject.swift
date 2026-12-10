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

// MARK: - 기록

extension BotProject {
    var recordCount: Int { logs.count + events.count + errors.count }

    /// 콘솔, 이벤트, 오류 기록을 한 파일에 담을 글로 만든다.
    var exportedRecords: String {
        let eventLines = events.map { event in
            let outcome = switch event.outcome {
            case .completed(let milliseconds): "완료 \(milliseconds)ms"
            case .failed(let reason): "실패 \(reason)"
            }
            return "\(event.time) \(event.kind) [\(event.room)] \(event.sender): \(event.message) (\(outcome))"
        }
        let errorLines = errors.flatMap { error in
            ["\(error.time) \(error.name): \(error.message) (\(error.location))"] + error.stackTrace.map { "    \($0)" }
        }
        let sections = [
            ("콘솔", logs.map { "\($0.time) \($0.level.rawValue) \($0.message)" }),
            ("이벤트", eventLines),
            ("오류", errorLines)
        ]
        return sections
            .filter { !$0.1.isEmpty }
            .map { "[\($0.0)]\n" + $0.1.joined(separator: "\n") + "\n" }
            .joined(separator: "\n")
    }

    mutating func clearRecords() {
        logs = []
        events = []
        errors = []
        eventSummary = EventSummary(received: 0, handled: 0, failed: 0)
    }
}

// MARK: - 파일

extension BotProject {
    /// 폴더 안의 항목. 폴더가 nil이면 최상위 항목이다.
    func items(in folder: ProjectFile?) -> [ProjectFile] {
        guard let folder else { return files }
        return Self.find(folder.id, in: files)?.children ?? []
    }

    /// 같은 이름의 항목이 있으면 만들지 않고 nil을 돌려준다.
    @discardableResult
    mutating func addFile(named name: String, code: String = "", to folder: ProjectFile? = nil) -> ProjectFile? {
        let size = Int64(code.utf8.count).formatted(.byteCount(style: .file))
        let file = ProjectFile(
            id: Self.path(name, in: folder),
            name: name,
            detail: "\(ProjectFile.language(ofFileNamed: name)) · \(size)"
        )
        guard add(file, to: folder) else { return nil }
        savedCode[file.id] = code
        return file
    }

    mutating func addFolder(named name: String, to folder: ProjectFile?) {
        add(ProjectFile(id: Self.path(name, in: folder), name: name, detail: "0개 항목", children: []), to: folder)
    }

    /// 폴더를 지우면 안에 있는 파일도 함께 지운다.
    mutating func delete(_ file: ProjectFile) {
        func isDeleted(_ path: String) -> Bool { path == file.id || path.hasPrefix(file.id + "/") }

        files = Self.removing(file.id, from: files)
        documents.removeAll { isDeleted($0.path) }
        savedCode = savedCode.filter { !isDeleted($0.key) }
        if let selectedDocumentID, isDeleted(selectedDocumentID) {
            self.selectedDocumentID = documents.first?.id
        }
    }

    /// 같은 이름의 파일이 있는 폴더로는 옮기지 않는다.
    mutating func move(_ file: ProjectFile, to folder: ProjectFile) {
        let newID = Self.path(file.name, in: folder)
        guard !items(in: folder).contains(where: { $0.id == newID }) else { return }

        files = Self.removing(file.id, from: files)
        add(ProjectFile(id: newID, name: file.name, detail: file.detail), to: folder)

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

    @discardableResult
    private mutating func add(_ file: ProjectFile, to folder: ProjectFile?) -> Bool {
        guard !items(in: folder).contains(where: { $0.name == file.name }) else { return false }
        if let folder {
            files = Self.updatingChildren(of: folder.id, in: files) { $0 + [file] }
        } else {
            files.append(file)
        }
        return true
    }

    private static func path(_ name: String, in folder: ProjectFile?) -> String {
        folder.map { "\($0.id)/\(name)" } ?? name
    }

    private static func find(_ id: ProjectFile.ID, in files: [ProjectFile]) -> ProjectFile? {
        for file in files {
            if file.id == id { return file }
            if let found = find(id, in: file.children ?? []) { return found }
        }
        return nil
    }

    private static func removing(_ id: ProjectFile.ID, from files: [ProjectFile]) -> [ProjectFile] {
        guard let slash = id.lastIndex(of: "/") else { return files.filter { $0.id != id } }
        return updatingChildren(of: String(id[..<slash]), in: files) { $0.filter { $0.id != id } }
    }

    private static func updatingChildren(
        of folderID: ProjectFile.ID,
        in files: [ProjectFile],
        change: ([ProjectFile]) -> [ProjectFile]
    ) -> [ProjectFile] {
        files.map { file in
            guard let children = file.children else { return file }
            var file = file
            if file.id == folderID {
                let newChildren = change(children)
                file.children = newChildren
                file.detail = "\(newChildren.count)개 항목"
            } else {
                file.children = updatingChildren(of: folderID, in: children, change: change)
            }
            return file
        }
    }
}
