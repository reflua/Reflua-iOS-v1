import SwiftUI

/// 항목 이름과 숫자를 보여 주는 작은 카드.
struct MetricCard: View {
    let title: String
    let value: String
    var valueColor = Color.textPrimary

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space4) {
            Text(title)
                .typography(.caption)
                .foregroundStyle(Color.textTertiary)
            Text(value)
                .typography(.title)
                .foregroundStyle(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(Spacing.space16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    MetricCard(title: "수신", value: "248")
        .padding(Spacing.space24)
}
