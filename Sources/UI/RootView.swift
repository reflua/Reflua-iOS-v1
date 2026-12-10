import SwiftUI

/// 앱을 켠 뒤 메인 화면까지의 이동.
///
/// 서버를 연결하기 전이라 로그인과 인증은 빈칸만 확인하고 잠시 기다렸다가 다음 화면으로 넘어간다.
/// 비밀번호는 저장하거나 보내지 않는다.
struct RootView: View {
    private enum Stage {
        case splash
        case start
        case main
    }

    private enum Route: Hashable {
        case login
        case device
        case verification
    }

    /// 서버 응답을 기다리는 단계.
    private enum Wait {
        case launch
        case deviceCreation
        case approval
    }

    @State private var stage = Stage.splash
    @State private var path: [Route] = []
    @State private var devicePhase = VirtualDeviceView.Phase.ready
    @State private var verificationPhase = VerificationView.Phase.waiting
    @State private var email = ""
    @State private var hasLoginFailed = false

    var body: some View {
        ZStack {
            switch stage {
            case .splash: SplashView()
            case .start: start
            case .main: MainFlowView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: stage)
        .task(id: wait) { await advance() }
    }

    private var start: some View {
        NavigationStack(path: $path) {
            IntroView { path = [.login] }
                .hidesNavigationBar()
                .navigationDestination(for: Route.self) { route in
                    destination(route)
                        .hidesNavigationBar()
                }
        }
    }

    @ViewBuilder
    private func destination(_ route: Route) -> some View {
        switch route {
        case .login:
            LoginView(hasFailed: hasLoginFailed, onBack: pop) { email, password in
                hasLoginFailed = email.isEmpty || password.isEmpty
                guard !hasLoginFailed else { return }
                self.email = email
                path = [.login, .device]
            }
        case .device:
            VirtualDeviceView(phase: devicePhase, email: email, onBack: pop) { devicePhase = .creating }
                // 화면이 다 넘어간 뒤에 되돌려 두어야 돌아왔을 때 다시 만들 수 있다.
                .onDisappear { devicePhase = .ready }
        case .verification:
            VerificationView(
                phase: verificationPhase,
                email: email,
                onBack: pop,
                onRequestAgain: { verificationPhase = .waiting },
                onStart: { stage = .main }
            )
        }
    }

    private func pop() {
        if !path.isEmpty { path.removeLast() }
    }

    private var wait: Wait? {
        switch (stage, path.last) {
        case (.splash, _): .launch
        case (.start, .device) where devicePhase == .creating: .deviceCreation
        case (.start, .verification) where verificationPhase == .waiting: .approval
        default: nil
        }
    }

    /// 서버 응답을 기다리는 단계를 대신한다.
    private func advance() async {
        guard let wait else { return }
        do {
            try await Task.sleep(for: .seconds(2))
        } catch {
            // 기다리는 동안 다른 화면으로 이동했다.
            return
        }
        switch wait {
        case .launch:
            stage = .start
        case .deviceCreation:
            verificationPhase = .waiting
            path = [.login, .device, .verification]
        case .approval:
            verificationPhase = .completed
        }
    }
}
