import SwiftUI

struct UserAddSheet: View {
    let mode: UserFilterMode
    let isIDTaken: (FilteredUser.ID) -> Bool
    let onAdd: (FilteredUser) -> Void

    @State private var name = ""
    @State private var userID = ""

    private var user: FilteredUser {
        FilteredUser(
            id: userID.trimmingCharacters(in: .whitespaces),
            name: name.trimmingCharacters(in: .whitespaces)
        )
    }

    var body: some View {
        let isTaken = isIDTaken(user.id)

        BottomSheet {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                Text(mode == .allowList ? "허용할 사용자 추가" : "차단할 사용자 추가")
                    .typography(.setting)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                FormTextField(label: "이름", placeholder: "사용자 이름", text: $name)
                FormTextField(label: "사용자 ID", placeholder: "38120921", text: $userID)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if isTaken {
                    Text("이미 목록에 있는 ID예요.")
                        .typography(.caption)
                        .foregroundStyle(Color.statusError)
                }
                Button("추가하기") { onAdd(user) }
                    .buttonStyle(.refluaPrimary)
                    .disabled(user.name.isEmpty || user.id.isEmpty || isTaken)
            }
        }
        .environment(\.usesSettingTypography, true)
    }
}

#Preview {
    Color.bgPage.sheet(isPresented: .constant(true)) {
        UserAddSheet(mode: .blockList, isIDTaken: { _ in false }, onAdd: { _ in })
    }
}
