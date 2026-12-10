import SwiftUI

struct ConsoleResetSheet: View {
    let lineCount: Int
    let onExportAndReset: () -> Void
    let onReset: () -> Void

    @State private var height: CGFloat = 254

    var body: some View {
        VStack(spacing: Spacing.space16) {
            Capsule()
                .fill(Color.borderDefault)
                .frame(width: 36, height: 4)
                .accessibilityHidden(true)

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
        .padding(.horizontal, Spacing.space24)
        .padding(.top, Spacing.space12)
        .padding(.bottom, Spacing.space24)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(height)])
        .presentationCornerRadius(20)
        .presentationBackground(Color.bgSurface)
    }
}
