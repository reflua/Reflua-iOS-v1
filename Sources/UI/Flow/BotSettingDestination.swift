import SwiftUI

/// 봇 설정에서 고른 항목의 세부 화면. 저장하면 설정 화면으로 돌아간다.
struct BotSettingDestination: View {
    let item: BotSettingItem
    @Bindable var model: BotFlowModel
    let actions: BotScreenActions

    var body: some View {
        switch item {
        case .info:
            BotInfoEditView(profile: profile, actions: actions) { profile in
                model.bot.name = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
                model.bot.summary = profile.summary
                model.pop()
            }
        case .runtime:
            RuntimeSelectionView(selection: model.bot.language, actions: actions) { language in
                model.bot.language = language
                model.pop()
            }
        case .restart, .limits:
            ExecutionLimitView(limits: model.project.limits, actions: actions) { limits in
                model.project.limits = limits
                model.pop()
            }
        case .eventFilter:
            EventFilterView(filter: model.project.eventFilter, rooms: ChatRoom.samples, actions: actions) { filter in
                model.project.eventFilter = filter
                model.pop()
            }
        case .userFilter:
            UserFilterView(
                mode: $model.project.userFilterMode,
                allowedUsers: model.project.allowedUsers,
                blockedUsers: model.project.blockedUsers,
                actions: actions,
                onRemove: remove,
                onAdd: add
            )
        case .environment:
            EnvironmentVariablesView(
                variables: model.project.variables,
                actions: actions,
                onAdd: { variable in
                    model.project.variables.removeAll { $0.name == variable.name }
                    model.project.variables.append(variable)
                },
                onEdit: { id, variable in
                    guard let index = model.project.variables.firstIndex(where: { $0.id == id }) else { return }
                    model.project.variables[index] = variable
                }
            )
        }
    }

    private var profile: BotProfile {
        BotProfile(
            name: model.bot.name,
            summary: model.bot.summary,
            language: model.bot.language.rawValue,
            createdAt: model.project.statistics == nil ? "오늘" : BotProfile.sample.createdAt,
            lastRun: model.bot.lastRun
        )
    }

    private func add(_ user: FilteredUser) {
        if model.project.userFilterMode == .allowList {
            model.project.allowedUsers.append(user)
        } else {
            model.project.blockedUsers.append(user)
        }
    }

    private func remove(_ user: FilteredUser) {
        if model.project.userFilterMode == .allowList {
            model.project.allowedUsers.removeAll { $0.id == user.id }
        } else {
            model.project.blockedUsers.removeAll { $0.id == user.id }
        }
    }
}

struct PackageInstallFlowView: View {
    let model: BotFlowModel
    let actions: BotScreenActions

    @State private var registry = PackageRegistry.npm
    @State private var query = "date-fns"

    var body: some View {
        PackageInstallView(
            registry: $registry,
            query: $query,
            results: results,
            installation: model.installation,
            actions: actions,
            onInstall: { model.install($0) },
            onContinueInBackground: { model.pop() }
        )
    }

    /// 예시 검색 결과는 npm 패키지뿐이다.
    private var results: [PackageSearchResult] {
        guard registry == .npm, !query.isEmpty else { return [] }
        return PackageSearchResult.samples.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
}
