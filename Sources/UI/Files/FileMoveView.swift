import SwiftUI

struct FileMoveView: View {
    let botName: String
    let file: ProjectFile
    /// 파일이 들어 있는 최상위 폴더 이름.
    let currentFolder: String
    let folders: [ProjectFile]
    let actions: BotScreenActions
    let onOpenFolder: (ProjectFile) -> Void
    let onCancel: () -> Void

    @State private var menuFolder: ProjectFile?

    var body: some View {
        BotScreen(botName: botName, tab: .code, actions: actions) {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                MainTitle(title: "이동할 폴더 선택")
                InfoCard(title: "이동할 항목", detail: "\(file.name)\n현재 위치: 프로젝트 / \(currentFolder)")
                FilePathBar(path: "프로젝트 /")

                ScrollView {
                    LazyVStack(spacing: Spacing.space8) {
                        ForEach(folders) { folder in
                            FileRow(
                                badge: folder.badge,
                                name: folder.name,
                                detail: folder.name == currentFolder ? "현재 파일이 있는 폴더" : folder.detail,
                                onOpen: { onOpenFolder(folder) },
                                onShowMenu: { menuFolder = folder }
                            )
                        }
                    }
                }
                .frame(maxHeight: 224)

                VStack(alignment: .leading, spacing: Spacing.space8) {
                    Text("폴더를 열어 이동할 위치를 선택하세요.")
                        .typography(.caption)
                        .foregroundStyle(Color.textSecondary)
                    Button("취소", action: onCancel)
                        .buttonStyle(.refluaOutline)
                }
            }
            .padding(.horizontal, Spacing.space24)
            .padding(.top, Spacing.space24)
            .padding(.bottom, Spacing.space16)
        }
        .confirmationDialog(
            menuFolder?.name ?? "",
            isPresented: Binding(get: { menuFolder != nil }, set: { if !$0 { menuFolder = nil } }),
            titleVisibility: .visible,
            presenting: menuFolder
        ) { folder in
            Button("이 폴더로 이동") { onOpenFolder(folder) }
        }
    }
}

#Preview {
    FileMoveView(
        botName: "날씨 알림 봇",
        file: ProjectFile(id: "src/index.js", name: "index.js", detail: "JavaScript · 2.4KB"),
        currentFolder: "src",
        folders: ProjectFile.samples.filter(\.isFolder),
        actions: BotScreenActions(),
        onOpenFolder: { _ in },
        onCancel: {}
    )
}
