import SwiftUI

struct VirtualDeviceView: View {
    enum Phase {
        case ready
        case creating
        case failed
    }

    let phase: Phase
    let email: String
    let onBack: () -> Void
    let onCreate: () -> Void

    var body: some View {
        AccountLinkScreen(title: title, subtitle: subtitle, onBack: onBack) {
            switch phase {
            case .ready: ready
            case .creating: creating
            case .failed: failed
            }
        } footer: {
            Button(buttonTitle, action: onCreate)
                .buttonStyle(.refluaPrimary)
                .disabled(phase == .creating)
        }
    }

    private var ready: some View {
        VStack(alignment: .leading, spacing: Spacing.space12) {
            StatusCard(title: "Reflua 가상 기기", detail: email, verticalPadding: 49) {
                Image(.virtualDevice)
                    .frame(width: 56, height: 88)
            }
            NoteLines(lines: ["생성에는 잠시 시간이 걸릴 수 있어요.", "생성 후 기존 카카오톡 기기에서 인증해 주세요."])
        }
        .padding(.top, 67)
    }

    private var creating: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 37) {
                LoadingIndicator()
                Text("연결 공간 준비 중")
                    .typography(.body1)
                    .foregroundStyle(Color.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 128)

            NoteLines(lines: ["계정 확인 완료", "가상 기기 생성 중", "다음 단계에서 기기를 인증해요."])
                .padding(.top, 71)
        }
    }

    private var failed: some View {
        VStack(spacing: Spacing.space24) {
            Image(.alertCircle)
                .frame(width: 48, height: 48)
                .accessibilityHidden(true)
            Text("가상 기기 생성 실패")
                .typography(.large)
                .foregroundStyle(Color.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 123)
    }

    private var title: String {
        switch phase {
        case .ready: "나만의 연결 공간을 만들어요"
        case .creating: "가상 기기를 만들고 있어요"
        case .failed: "기기를 생성하지 못했어요"
        }
    }

    private var subtitle: String {
        switch phase {
        case .ready: "봇과 계정을 연결할 가상 기기를 생성해요."
        case .creating: "연결을 준비하는 동안 잠시만 기다려 주세요."
        case .failed: "연결 상태를 확인한 뒤 다시 시도해 주세요."
        }
    }

    private var buttonTitle: String {
        switch phase {
        case .ready: "가상 기기 생성하기"
        case .creating: "생성 중…"
        case .failed: "다시 생성하기"
        }
    }
}

#Preview("생성") {
    VirtualDeviceView(phase: .ready, email: "reflua@example.com", onBack: {}, onCreate: {})
}

#Preview("생성 중") {
    VirtualDeviceView(phase: .creating, email: "reflua@example.com", onBack: {}, onCreate: {})
}

#Preview("생성 실패") {
    VirtualDeviceView(phase: .failed, email: "reflua@example.com", onBack: {}, onCreate: {})
}
