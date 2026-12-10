import SwiftUI

struct CodeEditorView: View {
    let botName: String
    let actions: BotScreenActions
    var problems: [EditorProblem] = []
    var suggestion: CompletionSuggestion?
    let onOpenFiles: () -> Void
    let onSave: (EditorDocument) -> Void
    let onOpenSimulator: () -> Void
    let onShowProblems: () -> Void
    let onAcceptSuggestion: () -> Void

    @Binding private var documents: [EditorDocument]
    @Binding private var selectedID: EditorDocument.ID?
    @State private var isMorePresented = false
    @State private var isSearching: Bool
    @State private var query: String
    @State private var replacement: String

    init(
        botName: String,
        documents: Binding<[EditorDocument]>,
        selectedID: Binding<EditorDocument.ID?>,
        actions: BotScreenActions,
        problems: [EditorProblem] = [],
        suggestion: CompletionSuggestion? = nil,
        isSearching: Bool = false,
        query: String = "",
        replacement: String = "",
        onOpenFiles: @escaping () -> Void = {},
        onSave: @escaping (EditorDocument) -> Void = { _ in },
        onOpenSimulator: @escaping () -> Void = {},
        onShowProblems: @escaping () -> Void = {},
        onAcceptSuggestion: @escaping () -> Void = {}
    ) {
        self.botName = botName
        self.actions = actions
        self.problems = problems
        self.suggestion = suggestion
        self.onOpenFiles = onOpenFiles
        self.onSave = onSave
        self.onOpenSimulator = onOpenSimulator
        self.onShowProblems = onShowProblems
        self.onAcceptSuggestion = onAcceptSuggestion
        _documents = documents
        _selectedID = selectedID
        _isSearching = State(initialValue: isSearching)
        _query = State(initialValue: query)
        _replacement = State(initialValue: replacement)
    }

    private var selectedIndex: Int? { documents.firstIndex { $0.id == selectedID } }

    var body: some View {
        BotScreen(botName: botName, tab: .code, actions: actions) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.space16) {
                    fileTabs
                    toolbar

                    if let selectedIndex {
                        documentArea(documents[selectedIndex])
                    } else {
                        Text("파일을 열어 주세요.")
                            .typography(.small)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .padding(.horizontal, Spacing.space24)
                .padding(.top, Spacing.space24)
                .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        .confirmationDialog("더 보기", isPresented: $isMorePresented) {
            Button("모두 저장") { documents.indices.forEach(save) }
            if let selectedIndex {
                let document = documents[selectedIndex]
                Button(
                    document.isModified ? "저장하지 않고 닫기" : "파일 닫기",
                    role: document.isModified ? .destructive : nil
                ) { close(document) }
            }
            Button("이벤트 시뮬레이터", action: onOpenSimulator)
        }
    }

    private var fileTabs: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.space8) {
                ForEach(documents) { document in
                    EditorFileTab(
                        document: document,
                        isSelected: document.id == selectedID,
                        onSelect: { selectedID = document.id },
                        onClose: { close(document) }
                    )
                }
            }
        }
        .scrollIndicators(.hidden)
        .frame(minHeight: 40)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var toolbar: some View {
        HStack(spacing: Spacing.space8) {
            Button("파일", action: onOpenFiles)
                .buttonStyle(.refluaCompact(.ghost))
            Button("검색") { isSearching.toggle() }
                .buttonStyle(.refluaCompact(.ghost))
            Button("저장") { selectedIndex.map(save) }
                .buttonStyle(.refluaCompact(.primary))
            Button("⋯") { isMorePresented = true }
                .buttonStyle(.refluaCompact(.ghost))
                .accessibilityLabel("더 보기")
        }
        .lineLimit(1)
    }

    @ViewBuilder
    private func documentArea(_ document: EditorDocument) -> some View {
        let problem = problems.first { $0.path == document.path }

        Text(document.path.replacingOccurrences(of: "/", with: " / "))
            .typography(.caption)
            .foregroundStyle(Color.textSecondary)

        if isSearching {
            EditorSearchPanel(
                query: $query,
                replacement: $replacement,
                matchCount: query.isEmpty ? 0 : document.code.ranges(of: query).count,
                onReplaceOne: { replace(all: false) },
                onReplaceAll: { replace(all: true) }
            )
        }

        CodeArea(
            code: codeBinding(document.id),
            query: isSearching ? query : "",
            problem: problem,
            suggestion: suggestion,
            onAcceptSuggestion: onAcceptSuggestion
        )
        .id(document.id)
        .frame(height: codeHeight(hasProblem: problem != nil))
        .keepsKeyboardOnTap()

        Text("\(document.language) · UTF-8 · 들여쓰기 2칸")
            .typography(.caption)
            .foregroundStyle(Color.textSecondary)

        if isSearching {
            Text("현재 열린 파일에서만 문자열을 바꿔요.")
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
        }

        if let problem {
            EditorProblemCard(problem: problem)
            Button("문제 \(problems.count)개 모두 보기", action: onShowProblems)
                .buttonStyle(.refluaCompact(.outline))
        }
    }

    private func codeHeight(hasProblem: Bool) -> CGFloat {
        if isSearching { return 144 }
        if hasProblem { return 224 }
        return suggestion == nil ? 340 : 300
    }

    private func close(_ document: EditorDocument) {
        documents.removeAll { $0.id == document.id }
        if selectedID == document.id {
            selectedID = documents.first?.id
        }
    }

    private func save(at index: Int) {
        documents[index].isModified = false
        onSave(documents[index])
    }

    private func codeBinding(_ id: EditorDocument.ID) -> Binding<String> {
        Binding {
            documents.first { $0.id == id }?.code ?? ""
        } set: { code in
            guard let index = documents.firstIndex(where: { $0.id == id }), documents[index].code != code else { return }
            documents[index].code = code
            documents[index].isModified = true
        }
    }

    private func replace(all: Bool) {
        guard let selectedIndex, !query.isEmpty else { return }
        let code = documents[selectedIndex].code
        documents[selectedIndex].code = code.replacing(query, with: replacement, maxReplacements: all ? .max : 1)
        documents[selectedIndex].isModified = true
    }
}

private struct EditorFileTab: View {
    let document: EditorDocument
    let isSelected: Bool
    let onSelect: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onSelect) {
                Text(document.name)
                    .typography(.small)
                    .foregroundStyle(isSelected ? Color.textBrand : Color.textSecondary)
                    .padding(.leading, Spacing.space8)
                    .frame(minHeight: 40)
                    .contentShape(Rectangle())
            }
            .accessibilityAddTraits(isSelected ? .isSelected : [])

            if document.isModified {
                Image(.modifiedDot)
                    .padding(.horizontal, Spacing.space8)
                    .accessibilityLabel("저장하지 않은 변경")
            } else {
                Button(action: onClose) {
                    Text("×")
                        .typography(.small)
                        .foregroundStyle(Color.textSecondary)
                        .padding(.horizontal, Spacing.space8)
                        .frame(minHeight: 40)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("\(document.name) 닫기")
            }
        }
        .buttonStyle(.plain)
        .background(
            isSelected ? Color.bgBrandMuted : Color.bgSubtle,
            in: RoundedRectangle(cornerRadius: Radius.radius8)
        )
    }
}

#Preview("기본") {
    @Previewable @State var documents = EditorDocument.samples()
    @Previewable @State var selectedID: EditorDocument.ID? = "src/index.js"
    CodeEditorView(
        botName: "날씨 알림 봇",
        documents: $documents,
        selectedID: $selectedID,
        actions: BotScreenActions()
    )
}

#Preview("검색") {
    CodeEditorView(
        botName: "날씨 알림 봇",
        documents: .constant(EditorDocument.samples()),
        selectedID: .constant("src/index.js"),
        actions: BotScreenActions(),
        isSearching: true,
        query: "forecast",
        replacement: "weather"
    )
}

#Preview("자동 완성") {
    CodeEditorView(
        botName: "날씨 알림 봇",
        documents: .constant(EditorDocument.samples(
            indexCode: EditorDocument.sampleCode.replacingOccurrences(of: "reply(forecast);", with: "rep"),
            isModified: true
        )),
        selectedID: .constant("src/index.js"),
        actions: BotScreenActions(),
        suggestion: .sample
    )
}

#Preview("오류") {
    CodeEditorView(
        botName: "날씨 알림 봇",
        documents: .constant(EditorDocument.samples(
            indexCode: EditorDocument.sampleCode.replacingOccurrences(of: "forecast);", with: "forecast;")
        )),
        selectedID: .constant("src/index.js"),
        actions: BotScreenActions(),
        problems: [.sample]
    )
}
