import SwiftUI

enum BotTemplate: String, CaseIterable, Identifiable {
    case empty = "빈 프로젝트"
    case command = "명령어 봇"
    case event = "이벤트 봇"

    var id: Self { self }
}

struct BotDraft {
    var name = ""
    var summary = ""
    var language = BotLanguage.javaScript
    var template = BotTemplate.empty

    var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }
}

struct BotCreationView: View {
    let onSelectTab: (MainTab) -> Void
    let onCreate: (BotDraft) -> Void
    let onCancel: () -> Void

    @State private var draft: BotDraft
    @FocusState private var focus: Field?

    private enum Field { case name, summary }

    init(
        defaultLanguage: BotLanguage = .javaScript,
        onSelectTab: @escaping (MainTab) -> Void,
        onCreate: @escaping (BotDraft) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onSelectTab = onSelectTab
        self.onCreate = onCreate
        self.onCancel = onCancel
        _draft = State(initialValue: BotDraft(language: defaultLanguage))
    }

    var body: some View {
        MainScreen(tab: .bots, onSelectTab: onSelectTab) {
            MainTitle(title: "새 봇 만들기")
        } content: {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.space16) {
                    CompactTextField(label: "프로젝트 이름", placeholder: "봇 이름을 입력해 주세요", text: $draft.name)
                        .focused($focus, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focus = .summary }
                    CompactTextField(label: "설명", placeholder: "봇의 역할을 입력해 주세요", text: $draft.summary)
                        .focused($focus, equals: .summary)
                        .submitLabel(.done)

                    fieldGroup("실행 언어") {
                        HStack(spacing: Spacing.space8) {
                            ForEach(BotLanguage.allCases) { language in
                                languageButton(language)
                            }
                        }
                    }

                    fieldGroup("프로젝트 템플릿") {
                        HStack(spacing: Spacing.space8) {
                            ForEach(BotTemplate.allCases) { template in
                                templateButton(template)
                            }
                        }
                    }

                    fieldGroup("저장 위치") {
                        Text("앱 내부 / Reflua / projects")
                            .typography(.small)
                            .foregroundStyle(Color.textPrimary)
                            .padding(.horizontal, Spacing.space12)
                            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                            .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
                        Text("앱에서 허용된 저장 위치만 사용할 수 있어요.")
                            .typography(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }

                    Button("봇 만들기") { onCreate(draft) }
                        .buttonStyle(.refluaPrimary)
                        .disabled(!draft.isValid)
                    Button("취소", action: onCancel)
                        .buttonStyle(.refluaOutline)
                }
                .padding(.horizontal, Spacing.space24)
                .padding(.bottom, Spacing.space16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func fieldGroup(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            Text(title)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
            content()
        }
    }

    private func languageButton(_ language: BotLanguage) -> some View {
        let isSelected = language == draft.language

        return Button {
            draft.language = language
        } label: {
            RefluaChip(title: language.rawValue, isHighlighted: isSelected, horizontalPadding: Spacing.space8)
                .contentShape(Rectangle().inset(by: -Spacing.space8))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func templateButton(_ template: BotTemplate) -> some View {
        let isSelected = template == draft.template
        let shape = RoundedRectangle(cornerRadius: Radius.radius8)

        return Button {
            draft.template = template
        } label: {
            Text(template.rawValue)
                .typography(.small)
                .foregroundStyle(isSelected ? Color.textBrand : Color.textSecondary)
                .padding(.horizontal, Spacing.space16)
                .frame(minHeight: 40)
                .background(isSelected ? Color.bgBrandSubtle : .clear, in: shape)
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    BotCreationView(onSelectTab: { _ in }, onCreate: { _ in }, onCancel: {})
}
