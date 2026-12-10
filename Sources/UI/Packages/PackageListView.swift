import SwiftUI

struct BotPackage: Identifiable {
    let name: String
    let version: String
    var newVersion: String?

    var id: String { name }

    /// 시안에 있는 예시 값.
    static let samples = [
        BotPackage(name: "axios", version: "1.7.2", newVersion: "1.7.4"),
        BotPackage(name: "dayjs", version: "1.11.10"),
        BotPackage(name: "cheerio", version: "1.0.0"),
        BotPackage(name: "lodash", version: "4.17.21"),
        BotPackage(name: "node-cron", version: "3.0.3")
    ]
}

enum PackageRegistry: String, CaseIterable {
    case npm
    case pypi = "PyPI"
}

struct PackageListView: View {
    let botName: String
    let registry: PackageRegistry
    let packages: [BotPackage]
    let actions: BotScreenActions
    let onUpdate: ([BotPackage]) -> Void
    let onDelete: (BotPackage) -> Void
    let onInstall: () -> Void

    @State private var query = ""

    var body: some View {
        BotScreen(botName: botName, tab: .packages, actions: actions) {
            SettingScroll {
                SettingSearchField(placeholder: "패키지 검색", text: $query)

                HStack(spacing: Spacing.space8) {
                    SettingLabel(title: "설치된 패키지 \(packages.count) · \(registry.rawValue)")
                    if !outdated.isEmpty {
                        SettingTextButton(title: "모두 업데이트") { onUpdate(outdated) }
                    }
                }

                if !results.isEmpty {
                    SettingSection {
                        SettingList(items: results) { row($0) }
                    }
                }
            } footer: {
                Button("패키지 설치", action: onInstall)
                    .buttonStyle(.refluaPrimary)
            }
        }
    }

    private var outdated: [BotPackage] { packages.filter { $0.newVersion != nil } }

    private var results: [BotPackage] {
        query.isEmpty ? packages : packages.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    private func row(_ package: BotPackage) -> some View {
        HStack(spacing: Spacing.space8) {
            if let newVersion = package.newVersion {
                SettingLabel(
                    title: package.name,
                    detail: "v\(package.version) · \(newVersion) 업데이트 가능",
                    detailColor: .bgBrand
                )
                Button {
                    onUpdate([package])
                } label: {
                    RefluaChip(title: "업데이트")
                        .fixedSize()
                        .contentShape(Rectangle().inset(by: -Spacing.space8))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(package.name) 업데이트")
            } else {
                SettingLabel(title: package.name, detail: "v\(package.version) · 최신")
                SettingTextButton(title: "삭제", color: .textTertiary) { onDelete(package) }
                    .accessibilityLabel("\(package.name) 삭제")
            }
        }
        .padding(.vertical, Spacing.space16)
    }
}

#Preview {
    PackageListView(
        botName: "날씨 알림 봇",
        registry: .npm,
        packages: BotPackage.samples,
        actions: BotScreenActions(),
        onUpdate: { _ in },
        onDelete: { _ in },
        onInstall: {}
    )
}
