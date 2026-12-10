import SwiftUI

struct ConnectionErrorView: View {
    let onRetry: () -> Void

    /// 시안 프레임 높이. 기기 높이에 맞춰 세로 위치를 비율로 조정한다.
    private let designHeight: CGFloat = 844

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                Image(.moon)
                    .resizable()
                    .frame(width: 43, height: 43)
                    .offset(x: 2.5)
                    .accessibilityHidden(true)
                    .padding(.top, 304 * proxy.size.height / designHeight)

                Text("서버 연결에 실패했어요.")
                    .typography(.h3)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.top, 57)

                Text("서버에 연결하지 못했어요.\n인터넷 연결을 확인하고 다시 시도해 주세요.")
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.top, 10)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea()
        .overlay(alignment: .bottom) {
            Button("다시 시도", action: onRetry)
                .buttonStyle(.refluaPrimary)
                .padding(.horizontal, Spacing.space24)
                .padding(.bottom, 10)
        }
        .background(Color.bgPage)
    }
}

#Preview {
    ConnectionErrorView {}
}
