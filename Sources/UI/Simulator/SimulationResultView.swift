import SwiftUI

struct SimulationResult {
    let milliseconds: Int
    let reply: String
    let logs: [LogEntry]

    static let sample = SimulationResult(
        milliseconds: 128,
        reply: "서울 현재 12°C, 맑음\n오후에 바람이 강해요.",
        logs: LogEntry.make([
            ("12:10:02", .info, "simulate message ← 개발팀 단톡방"),
            ("12:10:02", .debug, "fetch weather?city=서울"),
            ("12:10:02", .info, "reply → \"서울 현재 12°C, 맑음\"")
        ])
    )
}

struct SimulationResultView: View {
    let result: SimulationResult
    let actions: BotScreenActions
    let onRunAgain: () -> Void
    let onOpenConsole: () -> Void

    var body: some View {
        FormScreen(
            title: "이벤트 시뮬레이터",
            heading: "스크립트가 응답했어요",
            detail: "실제 채팅방에는 보내지 않았어요.",
            spacing: Spacing.space16,
            actions: actions
        ) {
            replyCard

            Text("콘솔 출력")
                .typography(.small, weight: .semiBold)
                .foregroundStyle(Color.textPrimary)
                .accessibilityAddTraits(.isHeader)
            LogPanel(entries: result.logs)
        } footer: {
            Button("다시 실행", action: onRunAgain)
                .buttonStyle(.refluaOutline)
            Button("콘솔에서 보기", action: onOpenConsole)
                .buttonStyle(.refluaPrimary)
        }
    }

    private var replyCard: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            HStack {
                RefluaChip(title: "성공")
                Spacer(minLength: Spacing.space8)
                Text("처리 \(result.milliseconds.formatted())ms")
                    .typography(.caption)
                    .foregroundStyle(Color.textTertiary)
            }
            Text("봇 응답")
                .typography(.caption)
                .foregroundStyle(Color.textTertiary)
            Text(result.reply)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
                .padding(.horizontal, Spacing.space16)
                .padding(.vertical, Spacing.space12)
                .background(Color.bgSurface, in: RoundedRectangle(cornerRadius: Radius.radius12))
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
    }
}

#Preview {
    SimulationResultView(result: .sample, actions: BotScreenActions(), onRunAgain: {}, onOpenConsole: {})
}
