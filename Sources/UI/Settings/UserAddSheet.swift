import SwiftUI

struct UserAddSheet: View {
    let mode: UserFilterMode
    let isIDTaken: (FilteredUser.ID) -> Bool
    let onAdd: (FilteredUser) -> Void

    @State private var name = ""
    @State private var userID = ""
    @FocusState private var focus: Field?

    private enum Field { case name, userID }

    private var user: FilteredUser {
        FilteredUser(
            id: userID.trimmingCharacters(in: .whitespaces),
            name: name.trimmingCharacters(in: .whitespaces)
        )
    }

    var body: some View {
        let isTaken = isIDTaken(user.id)
        let canAdd = !user.name.isEmpty && !user.id.isEmpty && !isTaken

        BottomSheet {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                Text(mode == .allowList ? "허용할 사용자 추가" : "차단할 사용자 추가")
                    .typography(.setting)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                FormTextField(label: "이름", placeholder: "사용자 이름", text: $name)
                    .focused($focus, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focus = .userID }
                FormTextField(label: "사용자 ID", placeholder: "38120921", text: $userID)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .userID)
                    .submitLabel(.done)
                    .onSubmit { if canAdd { onAdd(user) } }
                if isTaken {
                    Text("이미 목록에 있는 ID예요.")
                        .typography(.caption)
                        .foregroundStyle(Color.statusError)
                }
                Button("추가하기") { onAdd(user) }
                    .buttonStyle(.refluaPrimary)
                    .disabled(!canAdd)
            }
        }
        .environment(\.usesSettingTypography, true)
        .onAppear { focus = .name }
    }
}

#Preview {
    Color.bgPage.sheet(isPresented: .constant(true)) {
        UserAddSheet(mode: .blockList, isIDTaken: { _ in false }, onAdd: { _ in })
    }
}
