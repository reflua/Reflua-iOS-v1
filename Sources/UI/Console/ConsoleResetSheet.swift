import SwiftUI

struct ConsoleResetSheet: View {
    let lineCount: Int
    let onExportAndReset: () -> Void
    let onReset: () -> Void

    var body: some View {
        BottomSheet {
            VStack(alignment: .leading, spacing: Spacing.space8) {
                Text("기록을 초기화할까요?")
                    .typography(.title)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text("콘솔·이벤트·오류 기록 \(lineCount.formatted())줄이 삭제돼요.\n삭제 전에 .txt 파일로 내보낼 수 있어요.")
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: Spacing.space8) {
                Button("내보낸 뒤 초기화", action: onExportAndReset)
                    .buttonStyle(.refluaOutline)
                Button("바로 초기화", action: onReset)
                    .buttonStyle(.refluaPrimary)
            }
        }
    }
}
