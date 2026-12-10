import SwiftUI

struct RefluaChip: View {
    let title: String
    var horizontalPadding: CGFloat = Spacing.space12

    var body: some View {
        Text(title)
            .typography(.caption)
            .foregroundStyle(Color.textBrand)
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: 28)
            .background(Color.bgBrandMuted, in: Capsule())
    }
}

#Preview {
    RefluaChip(title: "● 실행 중")
}
