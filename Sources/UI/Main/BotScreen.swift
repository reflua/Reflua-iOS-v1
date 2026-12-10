import SwiftUI

enum BotTab: String, CaseIterable, Identifiable {
    case code = "코드"
    case console = "콘솔"
    case packages = "패키지"
    case settings = "설정"
    case analytics = "분석"

    var id: Self { self }
}

/// 봇 작업 화면들이 함께 쓰는 이동 동작.
struct BotScreenActions {
    var onBack: () -> Void = {}
    var onSelectBotTab: (BotTab) -> Void = { _ in }
    var onSelectMainTab: (MainTab) -> Void = { _ in }
}

/// 뒤로 가기, 봇 이름, 봇 탭이 있는 작업 화면의 공통 틀.
struct BotScreen<Content: View>: View {
    let botName: String
    let tab: BotTab
    let actions: BotScreenActions
    @ViewBuilder let content: Content

    var body: some View {
        BottomNavigationScreen(tab: .bots, onSelectTab: actions.onSelectMainTab) {
            BackTitleBar(title: botName, weight: tab == .console ? .bold : .medium, onBack: actions.onBack)
            tabBar

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(BotTab.allCases) { item in
                let isSelected = item == tab

                Button {
                    actions.onSelectBotTab(item)
                } label: {
                    Text(item.rawValue)
                        .typography(.small)
                        .foregroundStyle(isSelected ? Color.textBrand : Color.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .overlay(alignment: .bottom) {
                            if isSelected {
                                Rectangle().fill(Color.bgBrand).frame(height: 2)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, Spacing.space12)
        .background(alignment: .bottom) {
            Rectangle().fill(Color.bgMuted).frame(height: 1)
        }
    }
}

struct BackTitleBar: View {
    let title: String
    var weight = PretendardWeight.medium
    let onBack: () -> Void
    var trailingAction: (title: String, action: () -> Void)?

    var body: some View {
        HStack(spacing: Spacing.space12) {
            Button(action: onBack) {
                Image(.chevronForward)
                    .scaleEffect(x: -1)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로 가기")

            MainTitle(title: title, weight: weight)
                .lineLimit(1)
            Spacer(minLength: 0)

            if let trailingAction {
                Button(action: trailingAction.action) {
                    Text(trailingAction.title)
                        .typography(.setting)
                        .foregroundStyle(Color.bgBrand)
                        .padding(.horizontal, Spacing.space12)
                        .frame(minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Spacing.space12)
        .frame(minHeight: 56)
    }
}

#Preview {
    BotScreen(botName: "날씨 알림 봇", tab: .code, actions: BotScreenActions()) {
        Text("내용")
    }
}
