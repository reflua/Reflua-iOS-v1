import SwiftUI

struct FilteredUser: Identifiable {
    let id: String
    let name: String

    /// 시안에 있는 예시 값.
    static let blockedSamples = [
        FilteredUser(id: "3812…0921", name: "광고봇"),
        FilteredUser(id: "1190…4410", name: "익명 사용자")
    ]
}

enum UserFilterMode: String, CaseIterable {
    case everyone = "모두"
    case allowList = "허용 목록"
    case blockList = "차단 목록"
}

struct UserFilterView: View {
    @Binding var mode: UserFilterMode
    let allowedUsers: [FilteredUser]
    let blockedUsers: [FilteredUser]
    let actions: BotScreenActions
    let onRemove: (FilteredUser) -> Void
    let onAdd: (FilteredUser) -> Void

    @State private var query = ""
    @State private var isAddPresented = false

    var body: some View {
        SettingScreen(
            title: "사용자 필터",
            heading: "응답할 사용자를 정해요",
            detail: "차단한 사용자의 메시지는 봇이 처리하지 않아요.",
            actions: actions
        ) {
            RefluaSegmentedControl(
                options: UserFilterMode.allCases,
                selection: mode,
                title: { $0.rawValue },
                onSelect: { mode = $0 }
            )

            if mode != .everyone {
                SettingSearchField(placeholder: "이름 또는 ID 검색", text: $query)
                userList
            }
        } footer: {
            if mode != .everyone {
                Button("사용자 추가") { isAddPresented = true }
                    .buttonStyle(.refluaOutline)
            }
        }
        .sheet(isPresented: $isAddPresented) {
            UserAddSheet(mode: mode) { id in
                listedUsers.contains { $0.id == id }
            } onAdd: { user in
                isAddPresented = false
                query = ""
                onAdd(user)
            }
        }
    }

    private var listedUsers: [FilteredUser] { mode == .allowList ? allowedUsers : blockedUsers }

    private var users: [FilteredUser] {
        guard !query.isEmpty else { return listedUsers }
        return listedUsers.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.id.localizedCaseInsensitiveContains(query)
        }
    }

    @ViewBuilder
    private var userList: some View {
        let title = "\(mode == .allowList ? "허용" : "차단") \(users.count)명"

        if users.isEmpty {
            Text(title)
                .typography(.setting)
                .foregroundStyle(Color.textTertiary)
        } else {
            SettingSection(title: title) {
                SettingList(items: users) { user in
                    HStack(spacing: Spacing.space12) {
                        Image(.avatarPlaceholder)
                            .accessibilityHidden(true)
                        SettingLabel(title: user.name, detail: "ID \(user.id)")
                        SettingTextButton(title: "해제") { onRemove(user) }
                            .accessibilityLabel("\(user.name) 해제")
                    }
                    .padding(.vertical, Spacing.space16)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var mode = UserFilterMode.blockList
    UserFilterView(
        mode: $mode,
        allowedUsers: [],
        blockedUsers: FilteredUser.blockedSamples,
        actions: BotScreenActions(),
        onRemove: { _ in },
        onAdd: { _ in }
    )
}
