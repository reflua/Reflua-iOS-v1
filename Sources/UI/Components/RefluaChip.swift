import SwiftUI

struct RefluaChip: View {
    let title: String
    var isHighlighted = true
    var horizontalPadding: CGFloat = Spacing.space12

    var body: some View {
        Text(title)
            .typography(.caption)
            .foregroundStyle(isHighlighted ? Color.textBrand : Color.textSecondary)
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: 28)
            .background(isHighlighted ? Color.bgBrandMuted : Color.bgMuted, in: Capsule())
    }
}

#Preview {
    RefluaChip(title: "● 실행 중")
}
