import SwiftUI

/// 회색 바탕 위에서 하나를 고르는 구분 선택.
struct RefluaSegmentedControl<Option: Hashable>: View {
    let options: [Option]
    let selection: Option
    let title: (Option) -> String
    let onSelect: (Option) -> Void
    @Environment(\.usesSettingTypography) private var usesSettingTypography

    var body: some View {
        HStack(spacing: Spacing.space4) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection

                Button {
                    onSelect(option)
                } label: {
                    Text(title(option))
                        .typography(
                            usesSettingTypography ? .setting : .small,
                            weight: isSelected && !usesSettingTypography ? .semiBold : .medium
                        )
                        .foregroundStyle(isSelected ? Color.textPrimary : Color.textTertiary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.vertical, Spacing.space8)
                        .frame(maxWidth: .infinity)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: Radius.radius8)
                                    .fill(Color.bgSurface)
                                    .shadow(color: .black.opacity(0.06), radius: 1.5, y: 1)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Spacing.space4)
        .background(Color.bgMuted, in: RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    RefluaSegmentedControl(options: ["콘솔", "이벤트", "오류"], selection: "콘솔", title: { $0 }) { _ in }
        .padding(Spacing.space24)
}
