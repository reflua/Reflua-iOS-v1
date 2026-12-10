import SwiftUI

struct EnvironmentVariableSheet: View {
    private let isEditing: Bool
    private let unavailableNames: Set<String>
    private let onSave: (EnvironmentVariable) -> Void

    @State private var variable: EnvironmentVariable
    @State private var isValueVisible = false

    /// `editing`에 변수를 넣으면 그 값을 고치는 시트가 된다.
    init(
        editing variable: EnvironmentVariable? = nil,
        unavailableNames: Set<String> = [],
        onSave: @escaping (EnvironmentVariable) -> Void
    ) {
        isEditing = variable != nil
        self.unavailableNames = unavailableNames
        self.onSave = onSave
        _variable = State(initialValue: variable ?? EnvironmentVariable(name: "", value: "", isSecret: true))
    }

    var body: some View {
        let isNameTaken = unavailableNames.contains(variable.name)

        BottomSheet {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                Text(isEditing ? "환경 변수 편집" : "환경 변수 추가")
                    .typography(.setting)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                FormField(label: "이름") {
                    TextField("이름", text: $variable.name, prompt: prompt("SLACK_WEBHOOK"))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .tint(Color.bgBrand)
                }
                if isNameTaken {
                    Text("같은 이름의 환경 변수가 있어요.")
                        .typography(.caption)
                        .foregroundStyle(Color.statusError)
                }
                FormField(label: "값") {
                    valueField
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .tint(Color.bgBrand)
                    if variable.isSecret {
                        SettingTextButton(title: isValueVisible ? "숨기기" : "보기", color: .textTertiary) {
                            isValueVisible.toggle()
                        }
                    }
                }
                SettingToggle(
                    title: "비밀 값으로 저장",
                    detail: "로그와 화면에 값을 가려요.",
                    isOn: $variable.isSecret
                )
                Button(isEditing ? "저장하기" : "추가하기") { onSave(variable) }
                    .buttonStyle(.refluaPrimary)
                    .disabled(variable.name.isEmpty || variable.value.isEmpty || isNameTaken)
            }
        }
        .environment(\.usesSettingTypography, true)
    }

    @ViewBuilder
    private var valueField: some View {
        if variable.isSecret && !isValueVisible {
            SecureField("값", text: $variable.value, prompt: prompt("값을 입력해 주세요"))
        } else {
            TextField("값", text: $variable.value, prompt: prompt("값을 입력해 주세요"))
        }
    }

    private func prompt(_ text: String) -> Text {
        Text(text).foregroundStyle(Color.textMuted)
    }
}

#Preview {
    Color.bgPage.sheet(isPresented: .constant(true)) {
        EnvironmentVariableSheet { _ in }
    }
}
