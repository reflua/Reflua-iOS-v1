import SwiftUI

struct RefluaTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var isSecure = false

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label)
                .typography(.small, weight: .bold)
                .foregroundStyle(Color.textPrimary)
                .accessibilityHidden(true)

            field
                .focused($isFocused)
                .typography(.body2)
                .foregroundStyle(Color.textPrimary)
                .tint(Color.bgBrand)
                .accessibilityLabel(label)
                .padding(.horizontal, Spacing.space16)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
                .contentShape(Rectangle())
                .onTapGesture { isFocused = true }
                .keepsKeyboardOnTap()
        }
    }

    @ViewBuilder
    private var field: some View {
        let prompt = Text(placeholder).foregroundStyle(Color.textSecondary)

        if isSecure {
            SecureField(label, text: $text, prompt: prompt)
        } else {
            TextField(label, text: $text, prompt: prompt)
        }
    }
}

#Preview {
    @Previewable @State var email = ""
    RefluaTextField(label: "이메일", placeholder: "이메일 주소를 입력해 주세요", text: $email)
        .padding(Spacing.space24)
}
