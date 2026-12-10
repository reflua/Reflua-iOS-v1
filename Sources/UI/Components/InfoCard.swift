import SwiftUI

/// 제목과 설명이 있는 안내 카드.
struct InfoCard: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            Text(title)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
            Text(detail)
                .typography(.small)
                .foregroundStyle(Color.textSecondary)
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    InfoCard(title: "이동할 항목", detail: "index.js\n현재 위치: 프로젝트 / src")
        .padding(Spacing.space24)
}
