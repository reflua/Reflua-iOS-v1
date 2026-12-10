import SwiftUI

struct PackageSearchResult: Identifiable {
    let name: String
    let version: String
    let summary: String

    var id: String { name }

    /// 시안에 있는 예시 값.
    static let samples = [
        PackageSearchResult(name: "date-fns", version: "3.6.0", summary: "Modern JavaScript date utility"),
        PackageSearchResult(name: "date-fns-tz", version: "3.1.3", summary: "Time zone support for date-fns")
    ]
}

struct PackageInstallation {
    let name: String
    let version: String
    let progress: Double
    let logs: [String]

    /// 시안에 있는 예시 값.
    static let sample = PackageInstallation(
        name: "date-fns",
        version: "3.6.0",
        progress: 0.62,
        logs: ["resolving date-fns@3.6.0", "fetching 1 package (1.2MB)", "linking dependencies…"]
    )
}

struct PackageInstallView: View {
    @Binding var registry: PackageRegistry
    @Binding var query: String
    let results: [PackageSearchResult]
    var installation: PackageInstallation?
    let actions: BotScreenActions
    let onInstall: (PackageSearchResult) -> Void
    let onContinueInBackground: () -> Void

    var body: some View {
        SettingScreen(title: "패키지 설치", actions: actions) {
            RefluaSegmentedControl(
                options: PackageRegistry.allCases,
                selection: registry,
                title: { $0.rawValue },
                onSelect: { registry = $0 }
            )
            SettingSearchField(placeholder: "패키지 검색", text: $query)

            if !results.isEmpty {
                SettingSection(title: "검색 결과") {
                    SettingList(items: results) { row($0) }
                }
            }
            if let installation {
                PackageProgressCard(installation: installation)
            }
        } footer: {
            if installation != nil {
                Button("백그라운드에서 계속", action: onContinueInBackground)
                    .buttonStyle(.refluaOutline)
            }
        }
    }

    private func row(_ package: PackageSearchResult) -> some View {
        HStack(spacing: Spacing.space8) {
            SettingLabel(title: "\(package.name)  \(package.version)", detail: package.summary)
            if package.name == installation?.name {
                Text("설치 중")
                    .typography(.setting)
                    .foregroundStyle(Color.textMuted)
                    .fixedSize()
            } else {
                SettingTextButton(title: "설치") { onInstall(package) }
                    .accessibilityLabel("\(package.name) 설치")
            }
        }
        .padding(.vertical, Spacing.space16)
    }
}

private struct PackageProgressCard: View {
    let installation: PackageInstallation

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            HStack(spacing: Spacing.space8) {
                SettingLabel(title: "\(installation.name) \(installation.version) 설치 중")
                Text(installation.progress, format: .percent.precision(.fractionLength(0)))
                    .typography(.setting)
                    .foregroundStyle(Color.bgBrand)
            }
            ProgressBar(value: installation.progress)
                .accessibilityHidden(true)
            ForEach(installation.logs, id: \.self) { log in
                Text(verbatim: log)
                    .typography(.setting)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(20)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    @Previewable @State var registry = PackageRegistry.npm
    @Previewable @State var query = "date-fns"
    PackageInstallView(
        registry: $registry,
        query: $query,
        results: PackageSearchResult.samples,
        installation: .sample,
        actions: BotScreenActions(),
        onInstall: { _ in },
        onContinueInBackground: {}
    )
}
