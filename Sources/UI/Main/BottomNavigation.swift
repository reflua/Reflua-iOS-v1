import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case home = "홈"
    case bots = "봇"
    case worker = "Worker"
    case settings = "설정"

    var id: Self { self }
}

struct BottomNavigation: View {
    let selection: MainTab
    let onSelect: (MainTab) -> Void

    var body: some View {
        let surface = UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)

        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                let isSelected = tab == selection

                Button {
                    onSelect(tab)
                } label: {
                    Text(tab.rawValue)
                        .typography(.caption, weight: isSelected ? .bold : .regular)
                        .foregroundStyle(isSelected ? Color.textBrand : Color.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(
                            isSelected ? Color.bgBrandSubtle : .clear,
                            in: RoundedRectangle(cornerRadius: Radius.radius12)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, Spacing.space12)
        .padding(.top, Spacing.space8)
        .padding(.bottom, 14)
        .background {
            surface
                .fill(Color.bgPage)
                .strokeBorder(Color.borderDefault)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview {
    BottomNavigation(selection: .home) { _ in }
}
