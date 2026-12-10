import SwiftUI

struct VerificationView: View {
    enum Phase {
        case waiting
        /// 인증 요청이 만료되었거나 거절된 상태.
        case expired
        case completed
    }

    let phase: Phase
    let email: String
    let onBack: () -> Void
    let onRequestAgain: () -> Void
    let onStart: () -> Void

    var body: some View {
        switch phase {
        case .waiting: waiting
        case .expired: expired
        case .completed: completed
        }
    }

    private var waiting: some View {
        AccountLinkScreen(
            title: "카카오톡에서\n인증해 주세요",
            subtitle: "사용 중인 기기에서 로그인 요청을 승인해 주세요.",
            topPadding: 28,
            onBack: onBack
        ) {
            WaitingStatus()
                .padding(.top, 22)

            Text("이렇게 인증해 주세요")
                .typography(.large)
                .foregroundStyle(Color.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, Spacing.space24)

            VStack(alignment: .leading, spacing: Spacing.space24) {
                VerificationStep(number: 1, title: "기존 기기에서 카카오톡 열기", detail: "현재 로그인된 휴대폰을 사용해 주세요.")
                VerificationStep(number: 2, title: "새 기기 로그인 요청 확인", detail: "기기 정보를 확인한 뒤 요청을 승인해 주세요.")
                VerificationStep(number: 3, title: "로그인을 허용하고 돌아오기", detail: "승인이 확인되면 자동으로 연결돼요.")
            }
            .padding(.top, Spacing.space16)
        } footer: {
            VStack(spacing: Spacing.space12) {
                Text("로그인 요청이 보이지 않나요?")
                    .typography(.caption)
                    .foregroundStyle(Color.textSecondary)
                Button("인증 다시 요청", action: onRequestAgain)
                    .buttonStyle(.refluaOutline)
            }
        }
    }

    private var expired: some View {
        AccountLinkScreen(
            title: "인증을 다시 진행해 주세요",
            subtitle: "인증 요청이 만료되었거나 승인되지 않았어요.",
            onBack: onBack
        ) {
            VStack(alignment: .leading, spacing: Spacing.space12) {
                StatusCard(title: "인증을 완료하지 못했어요", titleStyle: .large, verticalPadding: 57) {
                    RedoIcon()
                }
                NoteLines(lines: ["기존 카카오톡 기기를 준비한 뒤", "인증 요청을 다시 보내 주세요."])
            }
            .padding(.top, 67)
        } footer: {
            Button("인증 다시 요청", action: onRequestAgain)
                .buttonStyle(.refluaPrimary)
        }
    }

    private var completed: some View {
        AccountLinkScreen(
            title: "이제 봇을 만들 준비가 됐어요",
            subtitle: "계정과 가상 기기가 연결되었어요.",
            onBack: onBack
        ) {
            VStack(alignment: .leading, spacing: Spacing.space12) {
                StatusCard(title: "계정 인증 완료", detail: email, detailSpacing: 19, verticalPadding: 43) {
                    Image(.checkCircle)
                        .frame(width: 64, height: 64)
                }
                NoteLines(lines: ["이제 Worker를 연결하고", "나만의 봇 프로젝트를 시작해 보세요."], spacing: 3)
            }
            .padding(.top, 67)
        } footer: {
            Button("Reflua 시작하기", action: onStart)
                .buttonStyle(.refluaPrimary)
        }
    }
}

private struct WaitingStatus: View {
    var body: some View {
        HStack(spacing: Spacing.space16) {
            Image(.virtualDeviceSmall)
                .frame(width: 48, height: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.space8) {
                Text("승인을 기다리고 있어요")
                    .typography(.large)
                    .foregroundStyle(Color.textBrand)
                Text("승인하면 자동으로 연결돼요.")
                    .typography(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(Spacing.space16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
        .accessibilityElement(children: .combine)
    }
}

private struct VerificationStep: View {
    let number: Int
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: Spacing.space12) {
            Text("\(number)")
                .typography(.caption)
                .foregroundStyle(Color.textBrand)
                .frame(width: 28, height: 28)
                .background(Color.bgBrandMuted, in: Circle())
            VStack(alignment: .leading, spacing: Spacing.space4) {
                Text(title)
                    .typography(.large)
                    .foregroundStyle(Color.textPrimary)
                Text(detail)
                    .typography(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .frame(minHeight: 48)
        .accessibilityElement(children: .combine)
    }
}

private struct RedoIcon: View {
    var body: some View {
        Image(.redoCircle)
            .frame(width: 40, height: 40)
            .overlay(alignment: .topLeading) {
                Image(.redoArrow)
                    .offset(x: 26, y: 5.17)
            }
    }
}

#Preview("대기") {
    VerificationView(phase: .waiting, email: "reflua@example.com", onBack: {}, onRequestAgain: {}, onStart: {})
}

#Preview("만료 및 거절") {
    VerificationView(phase: .expired, email: "reflua@example.com", onBack: {}, onRequestAgain: {}, onStart: {})
}

#Preview("완료") {
    VerificationView(phase: .completed, email: "reflua@example.com", onBack: {}, onRequestAgain: {}, onStart: {})
}
