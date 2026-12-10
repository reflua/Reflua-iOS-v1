import SwiftUI

struct FileExplorerView: View {
    let botName: String
    let files: [ProjectFile]
    let actions: BotScreenActions
    let onCreate: () -> Void
    let onImport: () -> Void
    let onOpen: (ProjectFile) -> Void
    let onShowMenu: (ProjectFile) -> Void

    @State private var expandedFolders: Set<ProjectFile.ID> = ["src"]

    private struct Row: Identifiable {
        let file: ProjectFile
        let depth: Int

        var id: ProjectFile.ID { file.id }
    }

    var body: some View {
        BotScreen(botName: botName, tab: .code, actions: actions) {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                MainTitle(title: "프로젝트 파일")
                FilePathBar(path: "프로젝트 /")

                HStack(spacing: Spacing.space8) {
                    Button("새로 만들기", action: onCreate)
                        .buttonStyle(.refluaPrimary)
                    Button("가져오기", action: onImport)
                        .buttonStyle(.refluaOutline)
                }

                ScrollView {
                    LazyVStack(spacing: Spacing.space8) {
                        ForEach(rows(in: files, depth: 0)) { row in
                            FileRow(
                                badge: row.file.badge,
                                name: title(of: row.file),
                                detail: row.file.detail,
                                onOpen: { open(row.file) },
                                onShowMenu: { onShowMenu(row.file) }
                            )
                            .padding(.leading, CGFloat(row.depth) * Spacing.space16)
                        }
                    }
                }

                Text("파일을 선택하면 항목 메뉴를 열 수 있어요.")
                    .typography(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
            .padding(.horizontal, Spacing.space24)
            .padding(.top, Spacing.space24)
            .padding(.bottom, Spacing.space16)
        }
    }

    private func rows(in files: [ProjectFile], depth: Int) -> [Row] {
        files.flatMap { file in
            let children = expandedFolders.contains(file.id) ? file.children ?? [] : []
            return [Row(file: file, depth: depth)] + rows(in: children, depth: depth + 1)
        }
    }

    private func title(of file: ProjectFile) -> String {
        guard let children = file.children, !children.isEmpty else { return file.name }
        return (expandedFolders.contains(file.id) ? "▾ " : "▸ ") + file.name
    }

    private func open(_ file: ProjectFile) {
        guard file.isFolder else { return onOpen(file) }
        expandedFolders.formSymmetricDifference([file.id])
    }
}

#Preview {
    FileExplorerView(
        botName: "날씨 알림 봇",
        files: ProjectFile.samples,
        actions: BotScreenActions(),
        onCreate: {},
        onImport: {},
        onOpen: { _ in },
        onShowMenu: { _ in }
    )
}
