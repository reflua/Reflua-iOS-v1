import SwiftUI

struct BotError: Identifiable {
    let id: Int
    let name: String
    let time: String
    let message: String
    let location: String
    var stackTrace: [String] = []
}

/// 선택한 오류는 자세히, 나머지는 목록으로 보여 준다.
struct ErrorLogView: View {
    let botName: String
    /// 기록된 오류가 없으면 `nil`이다.
    let error: BotError?
    let previousErrors: [BotError]
    let actions: BotScreenActions
    var onSelectSection: (ConsoleSection) -> Void = { _ in }
    var onSelectError: (BotError) -> Void = { _ in }
    var onOpenLocation: (BotError) -> Void = { _ in }

    var body: some View {
        ConsoleScreen(botName: botName, section: .errors, actions: actions, onSelectSection: onSelectSection) {
            if let error {
                detailCard(error)
            } else {
                Text("기록된 오류가 없어요.")
                    .typography(.small)
                    .foregroundStyle(Color.textTertiary)
            }

            if !previousErrors.isEmpty {
                Text("이전 오류")
                    .typography(.small, weight: .semiBold)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                previousList
            }
        } footer: {
            if let error {
                Button("오류 위치로 이동") { onOpenLocation(error) }
                    .buttonStyle(.refluaPrimary)
            }
        }
    }

    private func detailCard(_ error: BotError) -> some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            HStack {
                Text(error.name)
                    .typography(.large, weight: .semiBold)
                    .foregroundStyle(Color.statusError)
                Spacer(minLength: Spacing.space8)
                Text(error.time)
                    .logFont()
                    .foregroundStyle(Color.textMuted)
            }
            Text(error.message)
                .typography(.small)
                .foregroundStyle(Color.textPrimary)
            Text(error.location)
                .logFont()
                .foregroundStyle(Color.textTertiary)

            if !error.stackTrace.isEmpty {
                VStack(alignment: .leading, spacing: Spacing.space8) {
                    ForEach(error.stackTrace, id: \.self) { line in
                        Text(line)
                            .logFont()
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .padding(Spacing.space16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.bgSurface, in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(20)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
    }

    private var previousList: some View {
        VStack(spacing: Spacing.space12) {
            ForEach(previousErrors) { item in
                Button {
                    onSelectError(item)
                } label: {
                    HStack(spacing: Spacing.space8) {
                        VStack(alignment: .leading, spacing: Spacing.space4) {
                            Text(item.name)
                                .typography(.small, weight: .medium)
                                .foregroundStyle(Color.textPrimary)
                            Text("\(item.message) · \(item.location)")
                                .logFont()
                                .foregroundStyle(Color.textTertiary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                        Text(item.time)
                            .typography(.caption)
                            .foregroundStyle(Color.textMuted)
                            .fixedSize()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .surfaceCard(horizontalPadding: 20)
    }
}

extension BotError {
    static let sample = BotError(
        id: 0,
        name: "TypeError",
        time: "12:04:31",
        message: "Cannot read properties of undefined (reading 'text')",
        location: "main.js : 42 · 이벤트 message",
        stackTrace: [
            "at onMessage (main.js:42:18)",
            "at Bot.dispatch (reflua/sdk.js:118:9)",
            "at Worker.emit (reflua/worker.js:64:5)",
            "at process.tick (internal:7:21)"
        ]
    )

    static let previousSamples = [
        BotError(id: 1, name: "FetchError", time: "12:06:12", message: "timeout", location: "api.weather.kr"),
        BotError(id: 2, name: "SyntaxError", time: "어제 18:20", message: "Unexpected token", location: "utils.js:8")
    ]
}

#Preview {
    ErrorLogView(
        botName: "날씨 알림 봇",
        error: .sample,
        previousErrors: BotError.previousSamples,
        actions: BotScreenActions()
    )
}
