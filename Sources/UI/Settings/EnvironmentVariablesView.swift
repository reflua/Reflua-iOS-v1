import SwiftUI

struct EnvironmentVariable: Identifiable {
    var name: String
    var value: String
    var isSecret: Bool

    var id: String { name }

    /// 비밀 값은 길이를 짐작할 수 없도록 항상 같은 개수의 점으로 가린다.
    var displayValue: String { isSecret ? String(repeating: "•", count: 12) : value }

    /// 시안에 있는 예시 값.
    static let samples = [
        EnvironmentVariable(name: "WEATHER_API_KEY", value: "", isSecret: true),
        EnvironmentVariable(name: "KAKAO_ROOM_ID", value: "", isSecret: true),
        EnvironmentVariable(name: "DEFAULT_CITY", value: "서울", isSecret: false),
        EnvironmentVariable(name: "LOG_LEVEL", value: "info", isSecret: false)
    ]
}

struct EnvironmentVariablesView: View {
    let variables: [EnvironmentVariable]
    let actions: BotScreenActions
    let onAdd: (EnvironmentVariable) -> Void
    /// 고치기 전 이름과 고친 변수를 전달한다.
    let onEdit: (EnvironmentVariable.ID, EnvironmentVariable) -> Void

    @State private var isAddPresented = false
    @State private var editingVariable: EnvironmentVariable?

    var body: some View {
        SettingScreen(
            title: "환경 변수",
            heading: "환경 변수",
            detail: "비밀 값은 기기에 암호화해 저장하고\n로그에 표시하지 않아요.",
            actions: actions,
            trailingAction: (title: "추가", action: { isAddPresented = true })
        ) {
            if !variables.isEmpty {
                SettingSection {
                    SettingList(items: variables) { variable in
                        HStack(spacing: Spacing.space8) {
                            SettingLabel(title: variable.name, detail: variable.displayValue)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(variable.name)
                                .accessibilityValue(variable.isSecret ? "비밀 값" : variable.value)
                            if variable.isSecret {
                                RefluaChip(title: "비밀", isHighlighted: false)
                                    .accessibilityHidden(true)
                            } else {
                                SettingTextButton(title: "편집") { editingVariable = variable }
                                    .accessibilityLabel("\(variable.name) 편집")
                            }
                        }
                        .padding(.vertical, Spacing.space16)
                    }
                }
                Text(verbatim: "코드에서 process.env.\(variables[0].name) 로 읽을 수 있어요.")
                    .typography(.setting)
                    .foregroundStyle(Color.textTertiary)
            }
        } footer: {
            EmptyView()
        }
        .sheet(isPresented: $isAddPresented) {
            // 비밀 값은 다시 볼 수 없어서 같은 이름으로 추가해 바꾼다.
            EnvironmentVariableSheet(
                unavailableNames: Set(variables.filter { !$0.isSecret }.map(\.name)),
                replaceableNames: Set(variables.filter(\.isSecret).map(\.name))
            ) { variable in
                isAddPresented = false
                onAdd(variable)
            }
        }
        .sheet(item: $editingVariable) { original in
            EnvironmentVariableSheet(
                editing: original,
                unavailableNames: Set(variables.map(\.name)).subtracting([original.name])
            ) { variable in
                editingVariable = nil
                onEdit(original.id, variable)
            }
        }
    }
}

#Preview {
    EnvironmentVariablesView(
        variables: EnvironmentVariable.samples,
        actions: BotScreenActions(),
        onAdd: { _ in },
        onEdit: { _, _ in }
    )
}
