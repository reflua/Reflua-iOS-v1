import SwiftUI

enum ConsoleSection: String, CaseIterable {
    case console = "콘솔"
    case events = "이벤트"
    case errors = "오류"
}

/// 콘솔, 이벤트, 오류 화면의 공통 틀. 아래 버튼은 스크롤과 상관없이 고정된다.
struct ConsoleScreen<Content: View, Footer: View>: View {
    let botName: String
    let section: ConsoleSection
    let actions: BotScreenActions
    let onSelectSection: (ConsoleSection) -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        BotScreen(botName: botName, tab: .console, actions: actions) {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.space16) {
                        RefluaSegmentedControl(
                            options: ConsoleSection.allCases,
                            selection: section,
                            title: { $0.rawValue },
                            onSelect: onSelectSection
                        )
                        content
                    }
                    .padding(.horizontal, Spacing.space24)
                    .padding(.top, Spacing.space24)
                    .padding(.bottom, Spacing.space16)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)

                footer
                    .padding(.horizontal, Spacing.space24)
                    .padding(.vertical, Spacing.space16)
            }
        }
    }
}
