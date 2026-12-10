import SwiftUI

struct RuntimeEnvironment {
    struct Runtime: Identifiable {
        let language: BotLanguage
        let version: String

        var id: BotLanguage { language }
    }

    var defaultLanguage: BotLanguage
    let isServiceRunning: Bool
    let serviceDetail: String
    let runtimes: [Runtime]

    /// 시안에 있는 예시 값.
    static let sample = RuntimeEnvironment(
        defaultLanguage: .javaScript,
        isServiceRunning: true,
        serviceDetail: "배터리 최적화 예외가 허용되어 있어요.\n화면이 꺼져도 봇이 계속 동작해요.",
        runtimes: [
            Runtime(language: .javaScript, version: "QuickJS 2024-01"),
            Runtime(language: .typeScript, version: "tsc 5.4"),
            Runtime(language: .python, version: "CPython 3.12")
        ]
    )
}

struct RuntimeEnvironmentView: View {
    let environment: RuntimeEnvironment
    let actions: BotScreenActions
    let onChangeDefault: () -> Void

    var body: some View {
        SettingScreen(
            title: "실행 환경",
            heading: "실행 환경 설정",
            detail: "새 봇 프로젝트와 백그라운드 실행 방식을 정해요.",
            tab: .settings,
            actions: actions
        ) {
            SettingSection(title: "기본값") {
                SettingValueRow(
                    title: "새 프로젝트 기본 런타임",
                    value: environment.defaultLanguage.rawValue,
                    action: onChangeDefault
                )
            }
            SettingSection(title: "백그라운드 실행") {
                VStack(alignment: .leading, spacing: Spacing.space8) {
                    HStack(spacing: Spacing.space8) {
                        SettingLabel(title: "실행 서비스")
                        RefluaChip(
                            title: environment.isServiceRunning ? "실행 중" : "중지됨",
                            isHighlighted: environment.isServiceRunning
                        )
                    }
                    Text(environment.serviceDetail)
                        .typography(.setting)
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(.vertical, Spacing.space16)
                .accessibilityElement(children: .combine)
            }
            SettingSection(title: "내장 런타임") {
                SettingList(items: environment.runtimes) { runtime in
                    SettingValueRow(title: runtime.language.rawValue, value: runtime.version)
                }
            }
        } footer: {
            EmptyView()
        }
    }
}

#Preview {
    RuntimeEnvironmentView(environment: .sample, actions: BotScreenActions()) {}
}
