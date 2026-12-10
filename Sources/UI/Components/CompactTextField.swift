import SwiftUI

/// 메인 화면에서 쓰는 높이 48의 입력창.
struct CompactTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            Text(label)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
                .accessibilityHidden(true)

            TextField(label, text: $text, prompt: Text(placeholder).foregroundStyle(Color.textTertiary))
                .focused($isFocused)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
                .tint(Color.bgBrand)
                .accessibilityLabel(label)
                .padding(.horizontal, Spacing.space12)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
                .contentShape(Rectangle())
                .onTapGesture { isFocused = true }
                .keepsKeyboardOnTap()
        }
    }
}

#Preview {
    @Previewable @State var query = ""
    CompactTextField(label: "봇 검색", placeholder: "프로젝트 이름으로 검색", text: $query)
        .padding(Spacing.space24)
}
