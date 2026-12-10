import SwiftUI

struct EnvironmentVariableSheet: View {
    let onAdd: (EnvironmentVariable) -> Void

    @State private var variable = EnvironmentVariable(name: "", value: "", isSecret: true)
    @State private var isValueVisible = false

    var body: some View {
        BottomSheet {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                Text("환경 변수 추가")
                    .typography(.setting)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                FormField(label: "이름") {
                    TextField("이름", text: $variable.name, prompt: prompt("SLACK_WEBHOOK"))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .tint(Color.bgBrand)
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
                Button("추가하기") { onAdd(variable) }
                    .buttonStyle(.refluaPrimary)
                    .disabled(variable.name.isEmpty || variable.value.isEmpty)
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
