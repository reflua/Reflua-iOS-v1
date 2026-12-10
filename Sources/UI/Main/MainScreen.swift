import SwiftUI
import UIKit

/// 하단 내비게이션이 있는 화면의 바탕. 키보드가 열리면 내비게이션을 숨긴다.
struct BottomNavigationScreen<Content: View>: View {
    let tab: MainTab
    let onSelectTab: (MainTab) -> Void
    @ViewBuilder let content: Content

    @State private var isKeyboardVisible = false

    var body: some View {
        VStack(spacing: 0) {
            content

            if !isKeyboardVisible {
                BottomNavigation(selection: tab, onSelect: onSelectTab)
            }
        }
        .background(Color.bgPage)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            isKeyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            isKeyboardVisible = false
        }
    }
}

/// 상단 제목과 하단 내비게이션이 있는 메인 화면의 공통 틀.
struct MainScreen<Header: View, Content: View>: View {
    let tab: MainTab
    let onSelectTab: (MainTab) -> Void
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content

    var body: some View {
        BottomNavigationScreen(tab: tab, onSelectTab: onSelectTab) {
            header
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .topLeading)
                .padding(.horizontal, Spacing.space24)
                .padding(.top, Spacing.space12)

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

struct MainTitle: View {
    let title: String
    var weight = PretendardWeight.medium

    var body: some View {
        Text(title)
            .typography(.large, weight: weight)
            .foregroundStyle(Color.textPrimary)
            .accessibilityAddTraits(.isHeader)
    }
}
