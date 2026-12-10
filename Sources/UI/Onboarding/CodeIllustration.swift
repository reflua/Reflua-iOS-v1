import SwiftUI

struct CodeIllustration: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("나의 첫 번째 봇")
                .typography(.large)
                .foregroundStyle(Color.textPrimary)

            Rectangle()
                .fill(Color.bgMuted)
                .frame(height: 1)
                .padding(.top, 14)

            Group {
                Text(verbatim: "onMessage(message) {")
                    .padding(.top, 15)
                Text(verbatim: "reply(\"반가워요!\");")
                    .padding(.top, 11)
                    .padding(.leading, Spacing.space12)
                Text(verbatim: "}")
                    .padding(.top, 7)
            }
            .typography(.small)
            .foregroundStyle(Color.bgBrand)

            RefluaChip(title: "● 실행 중")
                .padding(.top, 11)
        }
        .padding(.horizontal, Spacing.space24)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgSurface, in: RoundedRectangle(cornerRadius: Radius.radius16))
        .padding(.horizontal, 36)
        .padding(.vertical, 44)
    }
}

#Preview {
    CodeIllustration()
}
