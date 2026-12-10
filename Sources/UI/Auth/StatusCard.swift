import SwiftUI

struct StatusCard<Icon: View>: View {
    let title: String
    var titleStyle: Typography = .body1
    var detail: String?
    var detailSpacing: CGFloat = 11
    let verticalPadding: CGFloat
    @ViewBuilder let icon: Icon

    var body: some View {
        VStack(spacing: 0) {
            icon
                .accessibilityHidden(true)
            Text(title)
                .typography(titleStyle)
                .foregroundStyle(Color.textPrimary)
                .padding(.top, Spacing.space24)
            if let detail {
                Text(detail)
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.top, detailSpacing)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Spacing.space16)
        .padding(.vertical, verticalPadding)
        .frame(maxWidth: .infinity)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: 20))
    }
}

/// 카드 아래에 붙는 안내 문구.
struct NoteLines: View {
    let lines: [String]
    var spacing: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(lines, id: \.self) { line in
                Text(line)
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(.leading, Spacing.space4)
    }
}
