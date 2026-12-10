import SwiftUI
import UniformTypeIdentifiers

struct FileImportView: View {
    let botName: String
    let destination: String
    let actions: BotScreenActions
    let onPick: (Result<URL, any Error>) -> Void
    let onCancel: () -> Void

    @State private var isPickerPresented = false

    var body: some View {
        BotScreen(botName: botName, tab: .code, actions: actions) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.space16) {
                    MainTitle(title: "파일 가져오기")
                    FilePathBar(path: "저장할 위치: \(destination)")
                    InfoCard(
                        title: "기기에 있는 파일을 가져와요",
                        detail: "파일 앱에서 파일을 선택합니다.\n선택한 파일은 현재 폴더에 복사돼요."
                    )
                    Button("기기에서 파일 선택") { isPickerPresented = true }
                        .buttonStyle(.refluaPrimary)
                    Text("원본 파일은 기기에 그대로 남아 있어요.")
                        .typography(.caption)
                        .foregroundStyle(Color.textSecondary)
                    Button("취소", action: onCancel)
                        .buttonStyle(.refluaOutline)
                }
                .padding(.horizontal, Spacing.space24)
                .padding(.vertical, Spacing.space24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .fileImporter(isPresented: $isPickerPresented, allowedContentTypes: [.item], onCompletion: onPick)
    }
}

#Preview {
    FileImportView(
        botName: "날씨 알림 봇",
        destination: "프로젝트 / src",
        actions: BotScreenActions(),
        onPick: { _ in },
        onCancel: {}
    )
}
