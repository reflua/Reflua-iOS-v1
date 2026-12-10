import SwiftUI

/// 0부터 1까지의 값을 채워 보여 주는 높이 8의 막대.
struct ProgressBar: View {
    let value: Double

    var body: some View {
        Capsule()
            .fill(Color.bgBrandMuted)
            .frame(height: 8)
            .overlay {
                GeometryReader { geometry in
                    Capsule()
                        .fill(Color.bgBrand)
                        .frame(width: geometry.size.width * min(max(value, 0), 1))
                }
            }
    }
}
