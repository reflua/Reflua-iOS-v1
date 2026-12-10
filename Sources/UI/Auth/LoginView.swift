import SwiftUI

struct LoginView: View {
    var hasFailed = false
    let onBack: () -> Void
    let onLogin: (_ email: String, _ password: String) -> Void

    @State private var email = ""
    @State private var password = ""
    @FocusState private var focus: Field?

    private enum Field { case email, password }

    var body: some View {
        AccountLinkScreen(
            title: "카카오톡 계정으로 시작해요",
            subtitle: "봇에 연결할 카카오톡 계정을 입력해 주세요.",
            topPadding: Spacing.space32,
            onBack: onBack
        ) {
            VStack(spacing: 20) {
                RefluaTextField(label: "이메일", placeholder: "이메일 주소를 입력해 주세요", text: $email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .email)
                    .submitLabel(.next)
                    .onSubmit { focus = .password }
                RefluaTextField(label: "비밀번호", placeholder: "비밀번호를 입력해 주세요", text: $password, isSecure: true)
                    .textContentType(.password)
                    .focused($focus, equals: .password)
                    .submitLabel(.go)
                    .onSubmit(logIn)
            }
            .padding(.top, 55)

            if !hasFailed {
                guide
                    .padding(.top, 48)
            }
        } footer: {
            VStack(alignment: .leading, spacing: 11) {
                if hasFailed {
                    Text("이메일 또는 비밀번호를 확인해 주세요.")
                        .typography(.small)
                        .foregroundStyle(Color.codeError)
                        .padding(.leading, Spacing.space4)
                }
                Button(hasFailed ? "다시 로그인" : "로그인", action: logIn)
                .buttonStyle(.refluaPrimary)
            }
        }
    }

    private func logIn() {
        focus = nil
        onLogin(email, password)
    }

    private var guide: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("계정 연결 안내")
                .typography(.small, weight: .bold)
                .foregroundStyle(Color.bgBrand)
                .padding(.bottom, Spacing.space4)
            Text("로그인 후 가상 기기를 생성하고,")
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
            Text("기존 카카오톡 기기에서 인증을 진행해요.")
                .typography(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 15)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
    }
}

#Preview("기본") {
    LoginView(onBack: {}, onLogin: { _, _ in })
}

#Preview("실패") {
    LoginView(hasFailed: true, onBack: {}, onLogin: { _, _ in })
}
