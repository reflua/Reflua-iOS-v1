import SwiftUI

struct EditorSearchPanel: View {
    @Binding var query: String
    @Binding var replacement: String
    let matchCount: Int
    let onReplaceOne: () -> Void
    let onReplaceAll: () -> Void

    @FocusState private var focus: Field?

    private enum Field { case query, replacement }

    var body: some View {
        VStack(spacing: Spacing.space8) {
            field("찾기", text: $query) {
                Text("\(min(1, matchCount)) / \(matchCount)")
                    .accessibilityLabel("일치 \(matchCount)개")
            }
            .focused($focus, equals: .query)
            .submitLabel(.next)
            .onSubmit { focus = .replacement }
            field("바꾸기", text: $replacement) { EmptyView() }
                .focused($focus, equals: .replacement)
                .submitLabel(.done)

            HStack(spacing: Spacing.space8) {
                Button("하나 바꾸기", action: onReplaceOne)
                    .buttonStyle(.refluaCompact(.outline))
                Button("모두 바꾸기", action: onReplaceAll)
                    .buttonStyle(.refluaCompact(.primary))
            }
            .disabled(matchCount == 0)
        }
        .keepsKeyboardOnTap()
        .onAppear { if query.isEmpty { focus = .query } }
    }

    private func field(_ label: String, text: Binding<String>, @ViewBuilder trailing: () -> some View) -> some View {
        HStack(spacing: Spacing.space4) {
            Text("\(label):")
                .accessibilityHidden(true)
            TextField(label, text: text, prompt: Text(verbatim: ""))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .tint(Color.bgBrand)
                .accessibilityLabel(label)
            trailing()
        }
        .typography(.small)
        .foregroundStyle(Color.textPrimary)
        .padding(.horizontal, Spacing.space12)
        .frame(minHeight: 48)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius8))
    }
}

struct EditorProblemCard: View {
    let problem: EditorProblem

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space4) {
            Text(problem.title)
                .typography(.small)
                .foregroundStyle(Color.codeError)
            Text(problem.message)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
            Text("\(problem.path) · \(problem.line)행 \(problem.column)열")
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.horizontal, Spacing.space16)
        .padding(.vertical, Spacing.space8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.codeErrorBg, in: RoundedRectangle(cornerRadius: Radius.radius8))
        .accessibilityElement(children: .combine)
    }
}
