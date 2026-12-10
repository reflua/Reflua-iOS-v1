import SwiftUI

struct SplashView: View {
    /// 시안 프레임 높이. 기기 높이에 맞춰 세로 위치를 비율로 조정한다.
    private let designHeight: CGFloat = 844

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.height / designHeight

            VStack(spacing: 0) {
                Image(.moon)
                    .accessibilityHidden(true)
                    .padding(.top, 288 * scale)

                Text("Reflua")
                    .typography(.h2)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.top, 26)

                Text("하루를 유용하게 만드는 시작")
                    .typography(.small)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.top, 7)

                LoadingIndicator()
                    .padding(.top, 144 * scale)

                Text("실행 환경과 연결 상태를 확인하고 있어요")
                    .typography(.caption)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.top, 17)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
        .background(Color.bgPage)
        .ignoresSafeArea()
    }
}

#Preview {
    SplashView()
}
