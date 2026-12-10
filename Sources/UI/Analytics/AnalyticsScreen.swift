import SwiftUI

enum AnalyticsSection: String, CaseIterable {
    case statistics = "실행 통계"
    case profiler = "프로파일러"
    case trend = "실행 추이"
}

/// 분석 탭의 세 화면이 함께 쓰는 틀.
struct AnalyticsScreen<Content: View, Footer: View>: View {
    let botName: String
    let section: AnalyticsSection
    let actions: BotScreenActions
    let onSelectSection: (AnalyticsSection) -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        BotScreen(botName: botName, tab: .analytics, actions: actions) {
            SettingScroll {
                RefluaSegmentedControl(
                    options: AnalyticsSection.allCases,
                    selection: section,
                    title: { $0.rawValue },
                    onSelect: onSelectSection
                )
                content
            } footer: {
                footer
            }
        }
    }
}

/// 조회 기간을 고르는 알약 모양 버튼들.
struct PeriodPicker<Period: Hashable>: View {
    let options: [Period]
    let title: (Period) -> String
    @Binding var selection: Period

    var body: some View {
        HStack(spacing: Spacing.space8) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection

                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .typography(.setting)
                        .foregroundStyle(isSelected ? Color.textOnBrand : Color.textSecondary)
                        .padding(.horizontal, Spacing.space16)
                        .padding(.vertical, Spacing.space8)
                        .background(isSelected ? Color.bgBrand : Color.bgSurface, in: Capsule())
                        .overlay {
                            if !isSelected {
                                Capsule().strokeBorder(Color.borderDefault)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

/// 이름과 값, 비율 막대를 함께 보여 주는 항목.
struct UsageItem: Identifiable {
    let name: String
    let value: String
    let ratio: Double

    var id: String { name }
}

struct UsageCard: View {
    let title: String
    let items: [UsageItem]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space12) {
            SettingLabel(title: title)
            ForEach(items) { item in
                VStack(spacing: Spacing.space8) {
                    HStack(spacing: Spacing.space8) {
                        Text(item.name)
                            .typography(.setting)
                            .foregroundStyle(Color.textSecondary)
                        Spacer(minLength: 0)
                        Text(item.value)
                            .typography(.setting)
                            .foregroundStyle(Color.textPrimary)
                    }
                    ProgressBar(value: item.ratio)
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(20)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
    }
}
