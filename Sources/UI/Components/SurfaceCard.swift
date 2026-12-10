import SwiftUI

extension View {
    /// 연한 브랜드 색 배경의 카드. 내용은 왼쪽으로 정렬한다.
    func surfaceCard(horizontalPadding: CGFloat = Spacing.space16) -> some View {
        padding(.horizontal, horizontalPadding)
            .padding(.vertical, Spacing.space16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
    }
}
