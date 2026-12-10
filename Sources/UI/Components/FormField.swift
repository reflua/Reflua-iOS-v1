import SwiftUI

/// 굵은 이름 아래에 높이 52의 입력 상자를 두는 항목.
struct FormField<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content
    @Environment(\.usesSettingTypography) private var usesSettingTypography

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            Text(label)
                .typography(usesSettingTypography ? .setting : .small, weight: usesSettingTypography ? .medium : .semiBold)
                .foregroundStyle(Color.textPrimary)
                .accessibilityHidden(true)

            HStack(spacing: Spacing.space8) { content }
                .typography(usesSettingTypography ? .setting : .body2)
                .foregroundStyle(Color.textPrimary)
                .padding(.horizontal, Spacing.space16)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
                .keepsKeyboardOnTap()
        }
    }
}

/// 직접 입력하는 항목.
struct FormTextField: View {
    let label: String
    var placeholder = ""
    @Binding var text: String

    var body: some View {
        FormField(label: label) {
            TextField(label, text: $text, prompt: Text(placeholder).foregroundStyle(Color.textMuted))
                .tint(Color.bgBrand)
                .accessibilityLabel(label)
        }
    }
}

/// 누르면 메뉴에서 하나를 고르는 항목.
struct FormPicker<Option: Hashable>: View {
    let label: String
    let options: [Option]
    let title: (Option) -> String
    @Binding var selection: Option

    var body: some View {
        Menu {
            Picker(label, selection: $selection) {
                ForEach(options, id: \.self) { Text(title($0)).tag($0) }
            }
        } label: {
            FormField(label: label) {
                Text(title(selection))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("변경")
                    .typography(.small)
                    .foregroundStyle(Color.textTertiary)
            }
            .multilineTextAlignment(.leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(title(selection))
    }
}
