import SwiftUI

struct ConsoleView: View {
    let botName: String
    let entries: [LogEntry]
    let lineCount: Int
    let isRunning: Bool
    let actions: BotScreenActions
    let onSelectSection: (ConsoleSection) -> Void
    /// 초기화하면 지워지는 콘솔, 이벤트, 오류 기록의 수.
    let recordCount: Int
    /// 파일로 내보낼 내용.
    let exportText: () -> String
    let onReset: () -> Void
    let onRun: () -> Void

    @State private var isSearching: Bool
    @State private var query: String
    @State private var levels: Set<LogLevel>
    @State private var isAutoScrollOn = true
    @State private var isResetPresented = false
    @State private var isExporterPresented = false
    @State private var isExportFailed = false
    @State private var resetsAfterExport = false
    @State private var exportDocument: LogDocument?
    @FocusState private var isSearchFocused: Bool

    init(
        botName: String,
        entries: [LogEntry],
        lineCount: Int? = nil,
        isRunning: Bool = true,
        actions: BotScreenActions,
        isSearching: Bool = false,
        query: String = "",
        levels: Set<LogLevel> = [],
        onSelectSection: @escaping (ConsoleSection) -> Void = { _ in },
        recordCount: Int? = nil,
        exportText: @escaping () -> String = { "" },
        onReset: @escaping () -> Void = {},
        onRun: @escaping () -> Void = {}
    ) {
        self.botName = botName
        self.entries = entries
        self.lineCount = lineCount ?? entries.count
        self.isRunning = isRunning
        self.actions = actions
        self.onSelectSection = onSelectSection
        self.recordCount = recordCount ?? self.lineCount
        self.exportText = exportText
        self.onReset = onReset
        self.onRun = onRun
        _isSearching = State(initialValue: isSearching)
        _query = State(initialValue: query)
        _levels = State(initialValue: levels)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ConsoleScreen(botName: botName, section: .console, actions: actions, onSelectSection: onSelectSection) {
                if entries.isEmpty {
                    emptyCard
                } else if isSearching {
                    searchContent
                } else {
                    toolbar
                    LogPanel(entries: entries)
                    SettingToggle(
                        title: "자동 스크롤",
                        detail: "새 로그가 생기면 맨 아래로 이동해요.",
                        isOn: $isAutoScrollOn
                    )
                    .id(Self.bottomID)
                }
            } footer: {
                if entries.isEmpty {
                    Button("봇 실행하기", action: onRun)
                        .buttonStyle(.refluaPrimary)
                }
            }
            .onChange(of: entries.last?.id) {
                guard isAutoScrollOn, !isSearching else { return }
                withAnimation { proxy.scrollTo(Self.bottomID, anchor: .bottom) }
            }
        }
        .sheet(isPresented: $isResetPresented) {
            // 시트가 닫힌 뒤에 열어야 내보내기 창이 나타난다.
            if resetsAfterExport { presentExporter() }
        } content: {
            ConsoleResetSheet(lineCount: recordCount) {
                resetsAfterExport = true
                isResetPresented = false
            } onReset: {
                isResetPresented = false
                onReset()
            }
        }
        .fileExporter(
            isPresented: $isExporterPresented,
            document: exportDocument,
            contentType: .plainText,
            defaultFilename: "\(botName) 로그"
        ) { result in
            switch result {
            case .success:
                if resetsAfterExport { onReset() }
            case .failure:
                isExportFailed = true
            }
        }
        .alert("로그를 내보내지 못했어요", isPresented: $isExportFailed) {
            Button("확인") {}
        } message: {
            Text("기록은 그대로 남아 있어요. 다시 시도해 주세요.")
        }
    }

    private func presentExporter() {
        exportDocument = LogDocument(text: exportText())
        isExporterPresented = true
    }

    private static let bottomID = "console-bottom"

    private var toolbar: some View {
        HStack(spacing: Spacing.space16) {
            HStack(spacing: Spacing.space8) {
                RefluaChip(title: isRunning ? "실행 중" : "중지됨", isHighlighted: isRunning)
                Text("\(lineCount.formatted())줄")
                    .typography(.caption)
                    .foregroundStyle(Color.textTertiary)
            }
            Spacer(minLength: 0)
            toolbarButton("검색", color: .bgBrand) {
                isSearching = true
                isSearchFocused = true
            }
            toolbarButton("내보내기", color: .bgBrand) {
                resetsAfterExport = false
                presentExporter()
            }
            toolbarButton("초기화", color: .textTertiary) {
                resetsAfterExport = false
                isResetPresented = true
            }
        }
        .lineLimit(1)
    }

    private func toolbarButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .typography(.small, weight: .medium)
                .foregroundStyle(color)
                .contentShape(Rectangle().inset(by: -Spacing.space8))
        }
        .buttonStyle(.plain)
    }

    private var results: [LogEntry] {
        entries.filter { entry in
            (levels.isEmpty || levels.contains(entry.level))
                && (query.isEmpty || entry.message.localizedCaseInsensitiveContains(query))
        }
    }

    @ViewBuilder
    private var searchContent: some View {
        HStack(spacing: Spacing.space8) {
            TextField("로그 검색", text: $query, prompt: Text("로그 검색").foregroundStyle(Color.textTertiary))
                .typography(.body2)
                .foregroundStyle(Color.textPrimary)
                .tint(Color.bgBrand)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isSearchFocused)
            toolbarButton(query.isEmpty ? "닫기" : "지우기", color: .textTertiary) {
                if query.isEmpty {
                    isSearching = false
                    levels = []
                } else {
                    query = ""
                }
            }
        }
        .padding(.horizontal, Spacing.space16)
        .frame(minHeight: 52)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
        .keepsKeyboardOnTap()

        HStack(spacing: Spacing.space8) {
            filterChip("전체", isSelected: levels.isEmpty) { levels = [] }
            ForEach([LogLevel.info, .warn, .error]) { level in
                filterChip(level.rawValue, isSelected: levels.contains(level)) {
                    levels.formSymmetricDifference([level])
                }
            }
        }

        Text(resultSummary)
            .typography(.caption)
            .foregroundStyle(Color.textTertiary)

        if !results.isEmpty {
            LogPanel(entries: results)
        }

        Text("레벨과 검색어를 함께 쓰면 필요한 기록만 볼 수 있어요.")
            .typography(.caption)
            .foregroundStyle(Color.bgBrand)
            .padding(Spacing.space16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
    }

    private var resultSummary: String {
        let names = LogLevel.allCases.filter(levels.contains).map(\.rawValue).joined(separator: ", ")
        return "검색 결과 \(results.count)건" + (names.isEmpty ? "" : " · \(names)")
    }

    private func filterChip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            RefluaChip(title: title, isHighlighted: isSelected)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var emptyCard: some View {
        VStack(spacing: Spacing.space8) {
            Image(.terminal)
                .accessibilityHidden(true)
            Text("아직 기록이 없어요")
                .typography(.large, weight: .semiBold)
                .foregroundStyle(Color.textPrimary)
            Text("봇을 실행하면 출력이 여기에 표시돼요.")
                .typography(.small)
                .foregroundStyle(Color.textTertiary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Spacing.space24)
        .padding(.vertical, 56)
        .frame(maxWidth: .infinity)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview("출력") {
    ConsoleView(botName: "날씨 알림 봇", entries: LogEntry.samples, lineCount: 1284, actions: BotScreenActions())
}

#Preview("검색") {
    ConsoleView(
        botName: "날씨 알림 봇",
        entries: LogEntry.timeoutSamples,
        actions: BotScreenActions(),
        isSearching: true,
        query: "timeout",
        levels: [.warn, .error]
    )
}

#Preview("기록 없음") {
    ConsoleView(botName: "날씨 알림 봇", entries: [], actions: BotScreenActions())
}
