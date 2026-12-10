import SwiftUI

/// 앱을 켠 뒤 메인 화면까지의 이동.
///
/// 서버를 연결하기 전이라 로그인과 인증은 빈칸만 확인하고 잠시 기다렸다가 다음 화면으로 넘어간다.
/// 비밀번호는 저장하거나 보내지 않는다.
struct RootView: View {
    private enum Step: Equatable {
        case splash
        case intro
        case login
        case device(VirtualDeviceView.Phase)
        case verification(VerificationView.Phase)
        case main
    }

    @State private var step = Step.splash
    @State private var email = ""
    @State private var hasLoginFailed = false

    var body: some View {
        content
            .task(id: step) { await advance() }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .splash:
            SplashView()
        case .intro:
            IntroView { step = .login }
        case .login:
            LoginView(hasFailed: hasLoginFailed, onBack: { step = .intro }) { email, password in
                hasLoginFailed = email.isEmpty || password.isEmpty
                guard !hasLoginFailed else { return }
                self.email = email
                step = .device(.ready)
            }
        case .device(let phase):
            VirtualDeviceView(
                phase: phase,
                email: email,
                onBack: { step = .login },
                onCreate: { step = .device(.creating) }
            )
        case .verification(let phase):
            VerificationView(
                phase: phase,
                email: email,
                onBack: { step = .device(.ready) },
                onRequestAgain: { step = .verification(.waiting) },
                onStart: { step = .main }
            )
        case .main:
            MainFlowView()
        }
    }

    /// 서버 응답을 기다리는 단계를 대신한다.
    private func advance() async {
        let next: Step
        switch step {
        case .splash: next = .intro
        case .device(.creating): next = .verification(.waiting)
        case .verification(.waiting): next = .verification(.completed)
        default: return
        }
        do {
            try await Task.sleep(for: .seconds(2))
            step = next
        } catch {
            // 기다리는 동안 다른 화면으로 이동했다.
        }
    }
}
