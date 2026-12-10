import SwiftUI

struct FileCreationSheet: View {
    enum Kind: String, CaseIterable {
        case file = "파일"
        case folder = "폴더"
    }

    /// 새 항목을 넣을 위치. 최상위면 nil.
    let folder: ProjectFile?
    let isNameTaken: (String) -> Bool
    let onCreate: (String, Kind) -> Void

    @State private var kind = Kind.file
    @State private var name = ""
    @FocusState private var isNameFocused: Bool

    private var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }

    private var canCreate: Bool { !trimmedName.isEmpty && errorMessage == nil }

    private var errorMessage: String? {
        if trimmedName.contains("/") { return "이름에 /는 쓸 수 없어요." }
        if isNameTaken(trimmedName) { return "같은 이름의 항목이 있어요." }
        return nil
    }

    var body: some View {
        BottomSheet {
            VStack(alignment: .leading, spacing: Spacing.space16) {
                Text("새로 만들기")
                    .typography(.title)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                RefluaSegmentedControl(
                    options: Kind.allCases,
                    selection: kind,
                    title: { $0.rawValue },
                    onSelect: { kind = $0 }
                )
                .keepsKeyboardOnTap()
                FormTextField(label: "이름", placeholder: kind == .file ? "index.js" : "handlers", text: $name)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isNameFocused)
                    .submitLabel(.done)
                    .onSubmit { if canCreate { onCreate(trimmedName, kind) } }
                Text(errorMessage ?? "만들 위치: 프로젝트 / \(folder?.id.replacingOccurrences(of: "/", with: " / ") ?? "")")
                    .typography(.caption)
                    .foregroundStyle(errorMessage == nil ? Color.textSecondary : Color.statusError)
                Button("만들기") { onCreate(trimmedName, kind) }
                    .buttonStyle(.refluaPrimary)
                    .disabled(!canCreate)
            }
        }
        .onAppear { isNameFocused = true }
    }
}

#Preview {
    Color.bgPage.sheet(isPresented: .constant(true)) {
        FileCreationSheet(folder: nil, isNameTaken: { $0 == "src" }, onCreate: { _, _ in })
    }
}
