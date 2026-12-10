import SwiftUI

struct ExecutionLimits {
    enum RestartDelay: String, CaseIterable {
        case immediately = "즉시"
        case tenSeconds = "10초"
        case oneMinute = "1분"
    }

    var cpuSeconds = 5
    var memoryMegabytes = 128
    var isAutoRestartOn = true
    var maxRetries = 3
    var restartDelay = RestartDelay.tenSeconds
}

struct ExecutionLimitView: View {
    let actions: BotScreenActions
    let onSave: (ExecutionLimits) -> Void

    @State private var limits: ExecutionLimits

    init(limits: ExecutionLimits, actions: BotScreenActions, onSave: @escaping (ExecutionLimits) -> Void) {
        self.actions = actions
        self.onSave = onSave
        _limits = State(initialValue: limits)
    }

    var body: some View {
        SettingScreen(
            title: "실행 제한",
            heading: "자원과 재시작을 정해요",
            detail: "봇이 기기를 너무 많이 쓰지 않도록 제한해요.",
            spacing: 20,
            actions: actions
        ) {
            SettingSection(title: "실행 제한") {
                SettingStepperRow(
                    title: "CPU 시간",
                    detail: "이벤트 1건당 최대 처리 시간",
                    unit: "초",
                    range: 1...60,
                    value: $limits.cpuSeconds
                )
                SettingDivider()
                SettingStepperRow(
                    title: "메모리",
                    detail: "초과하면 봇을 멈춰요",
                    unit: "MB",
                    range: 64...512,
                    step: 64,
                    value: $limits.memoryMegabytes
                )
            }
            SettingSection(title: "오류 시 재시작") {
                SettingToggle(
                    title: "자동 재시작",
                    detail: "예외로 멈추면 다시 시작해요.",
                    isOn: $limits.isAutoRestartOn
                )
                .padding(.vertical, Spacing.space16)

                Group {
                    SettingDivider()
                    SettingStepperRow(title: "최대 재시도", unit: "회", range: 1...10, value: $limits.maxRetries)
                    SettingDivider()
                    VStack(alignment: .leading, spacing: Spacing.space8) {
                        SettingLabel(title: "재시작 간격")
                        RefluaSegmentedControl(
                            options: ExecutionLimits.RestartDelay.allCases,
                            selection: limits.restartDelay,
                            title: { $0.rawValue },
                            onSelect: { limits.restartDelay = $0 }
                        )
                    }
                    .padding(.vertical, Spacing.space16)
                }
                .disabled(!limits.isAutoRestartOn)
                .opacity(limits.isAutoRestartOn ? 1 : 0.5)
            }
        } footer: {
            Button("저장") { onSave(limits) }
                .buttonStyle(.refluaPrimary)
        }
    }
}

#Preview {
    ExecutionLimitView(limits: ExecutionLimits(), actions: BotScreenActions()) { _ in }
}
