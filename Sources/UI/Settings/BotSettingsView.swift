import SwiftUI

enum BotSettingItem {
    case info
    case runtime
    case restart
    case limits
    case eventFilter
    case userFilter
    case environment
}

struct BotSettingsSummary {
    let runtime: String
    let restart: String
    let limits: String
    let eventFilter: String
    let userFilter: String
    let environment: String

    /// 시안에 있는 예시 값.
    static let sample = BotSettingsSummary(
        runtime: "JavaScript",
        restart: "최대 3회",
        limits: "5초 · 128MB",
        eventFilter: "2종 · 3개 방",
        userFilter: "차단 2명",
        environment: "4개"
    )
}

struct BotSettingsView: View {
    let botName: String
    let summary: BotSettingsSummary
    @Binding var isAutoStartOn: Bool
    let actions: BotScreenActions
    let onOpen: (BotSettingItem) -> Void

    var body: some View {
        BotScreen(botName: botName, tab: .settings, actions: actions) {
            SettingScroll(spacing: 20) {
                SettingSection(title: "기본") {
                    row("봇 정보", botName, .info)
                    SettingDivider()
                    row("런타임", summary.runtime, .runtime)
                }
                SettingSection(title: "실행") {
                    SettingToggle(
                        title: "봇 자동 실행",
                        detail: "실행 서비스가 다시 시작되면 봇도 켜요.",
                        isOn: $isAutoStartOn
                    )
                    .padding(.vertical, Spacing.space16)
                    SettingDivider()
                    row("오류 시 재시작", summary.restart, .restart)
                    SettingDivider()
                    row("실행 제한", summary.limits, .limits)
                }
                SettingSection(title: "처리 범위") {
                    row("이벤트 · 채팅방 필터", summary.eventFilter, .eventFilter)
                    SettingDivider()
                    row("사용자 필터", summary.userFilter, .userFilter)
                }
                SettingSection(title: "보안") {
                    row("환경 변수", summary.environment, .environment)
                }
            } footer: {
                EmptyView()
            }
        }
    }

    private func row(_ title: String, _ value: String, _ item: BotSettingItem) -> some View {
        SettingValueRow(title: title, value: value) { onOpen(item) }
    }
}

#Preview {
    @Previewable @State var isAutoStartOn = true
    BotSettingsView(
        botName: "날씨 알림 봇",
        summary: .sample,
        isAutoStartOn: $isAutoStartOn,
        actions: BotScreenActions()
    ) { _ in }
}
