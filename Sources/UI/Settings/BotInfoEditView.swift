import SwiftUI

struct BotProfile {
    var name: String
    var summary: String
    let language: String
    let createdAt: String
    let lastRun: String

    static let nameLimit = 30

    /// 시안에 있는 예시 값.
    static let sample = BotProfile(
        name: "날씨 알림 봇",
        summary: "채팅방에서 \"!날씨 지역\"을 입력하면\n현재 날씨를 알려줘요.",
        language: "JavaScript",
        createdAt: "2026.10.21",
        lastRun: "오늘 12:04"
    )
}

struct BotInfoEditView: View {
    let actions: BotScreenActions
    let onSave: (BotProfile) -> Void

    @State private var profile: BotProfile
    @FocusState private var isSummaryFocused: Bool

    init(profile: BotProfile, actions: BotScreenActions, onSave: @escaping (BotProfile) -> Void) {
        self.actions = actions
        self.onSave = onSave
        _profile = State(initialValue: profile)
    }

    var body: some View {
        SettingScreen(
            title: "봇 정보",
            heading: "봇 정보를 수정해요",
            detail: "목록과 상세 화면에 표시되는 이름과 설명이에요.",
            spacing: 20,
            actions: actions
        ) {
            FormField(label: "프로젝트명") {
                TextField("프로젝트명", text: $profile.name)
                    .tint(Color.bgBrand)
                    .submitLabel(.next)
                    .onSubmit { isSummaryFocused = true }
                    .onChange(of: profile.name) { _, name in
                        if name.count > BotProfile.nameLimit {
                            profile.name = String(name.prefix(BotProfile.nameLimit))
                        }
                    }
                Text("\(profile.name.count)/\(BotProfile.nameLimit)")
                    .foregroundStyle(Color.textTertiary)
            }
            FormField(label: "설명") {
                TextField("설명", text: $profile.summary, axis: .vertical)
                    .tint(Color.bgBrand)
                    .focused($isSummaryFocused)
                    .frame(minHeight: 72, alignment: .top)
                    .padding(.vertical, Spacing.space16)
            }
            infoCard
        } footer: {
            Button("저장") { onSave(profile) }
                .buttonStyle(.refluaPrimary)
                .disabled(profile.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var infoCard: some View {
        VStack(spacing: Spacing.space8) {
            infoRow("언어", profile.language)
            infoRow("만든 날", profile.createdAt)
            infoRow("최근 실행", profile.lastRun)
        }
        .padding(Spacing.space16)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .typography(.setting)
                .foregroundStyle(Color.textSecondary)
            Spacer(minLength: Spacing.space8)
            Text(value)
                .typography(.setting)
                .foregroundStyle(Color.textPrimary)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    BotInfoEditView(profile: .sample, actions: BotScreenActions()) { _ in }
}
