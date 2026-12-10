import SwiftUI

struct RuntimeSelectionView: View {
    let actions: BotScreenActions
    let onApply: (BotLanguage) -> Void

    @State private var selection: BotLanguage

    init(selection: BotLanguage, actions: BotScreenActions, onApply: @escaping (BotLanguage) -> Void) {
        self.actions = actions
        self.onApply = onApply
        _selection = State(initialValue: selection)
    }

    var body: some View {
        SettingScreen(
            title: "런타임",
            heading: "실행할 런타임을 골라요",
            detail: "봇 프로젝트에서 사용할 언어별 런타임이에요.",
            actions: actions
        ) {
            SettingSection {
                SettingList(items: BotLanguage.allCases) { language in
                    SettingChoiceRow(
                        mark: .radio,
                        title: language.rawValue,
                        detail: language.runtimeDetail,
                        isSelected: language == selection
                    ) {
                        selection = language
                    }
                }
            }
            VStack(alignment: .leading, spacing: Spacing.space4) {
                Text("런타임을 바꾸면 봇이 다시 시작돼요.")
                    .foregroundStyle(Color.bgBrand)
                    .typography(.setting)
                Text("설치된 패키지는 새 런타임에 맞게 다시 설치해야 해요.")
                    .foregroundStyle(Color.textSecondary)
                    .typography(.setting)
            }
            .padding(Spacing.space16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
        } footer: {
            Button("적용하기") { onApply(selection) }
                .buttonStyle(.refluaPrimary)
        }
    }
}

private extension BotLanguage {
    var runtimeDetail: String {
        switch self {
        case .javaScript: "Node.js 20 호환 · 기본값"
        case .typeScript: "tsx 4.7 · 실행 전 자동 변환"
        case .python: "CPython 3.12"
        }
    }
}

#Preview {
    RuntimeSelectionView(selection: .javaScript, actions: BotScreenActions()) { _ in }
}
