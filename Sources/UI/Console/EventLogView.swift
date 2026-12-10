import SwiftUI

struct BotEvent: Identifiable {
    enum Outcome {
        case completed(milliseconds: Int)
        case failed(reason: String)
    }

    let id: Int
    let kind: String
    let room: String
    let sender: String
    let time: String
    let message: String
    let outcome: Outcome
}

struct EventSummary {
    let received: Int
    let handled: Int
    let failed: Int

    static let sample = EventSummary(received: 248, handled: 241, failed: 7)
}

struct EventLogView: View {
    let botName: String
    let summary: EventSummary
    let events: [BotEvent]
    let actions: BotScreenActions
    var onSelectSection: (ConsoleSection) -> Void = { _ in }

    var body: some View {
        ConsoleScreen(botName: botName, section: .events, actions: actions, onSelectSection: onSelectSection) {
            HStack(spacing: Spacing.space8) {
                MetricCard(title: "수신", value: summary.received.formatted())
                MetricCard(title: "처리", value: summary.handled.formatted())
                MetricCard(title: "실패", value: summary.failed.formatted(), valueColor: .statusError)
            }

            if !events.isEmpty {
                VStack(spacing: Spacing.space16) {
                    ForEach(events) { event in
                        if event.id != events.first?.id {
                            Rectangle().fill(Color.bgBrandMuted).frame(height: 1)
                        }
                        EventRow(event: event)
                    }
                }
                .surfaceCard(horizontalPadding: 20)
            }
        } footer: {
            EmptyView()
        }
    }
}

private struct EventRow: View {
    let event: BotEvent

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            HStack(spacing: Spacing.space8) {
                RefluaChip(title: event.kind, isHighlighted: event.kind == "message")
                Text("\(event.room) · \(event.sender)")
                    .typography(.small, weight: .medium)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                Text(event.time)
                    .logFont()
                    .foregroundStyle(Color.textMuted)
            }
            Text(event.message)
                .typography(.small)
                .foregroundStyle(Color.textSecondary)
            outcome
                .typography(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var outcome: some View {
        switch event.outcome {
        case .completed(let milliseconds):
            Text("처리 완료 · \(milliseconds.formatted())ms").foregroundStyle(Color.statusSuccess)
        case .failed(let reason):
            Text("실패 · \(reason)").foregroundStyle(Color.statusError)
        }
    }
}

extension BotEvent {
    static let samples = [
        BotEvent(
            id: 0, kind: "message", room: "개발팀 단톡방", sender: "민준", time: "12:05:03",
            message: "!날씨 서울", outcome: .completed(milliseconds: 42)
        ),
        BotEvent(
            id: 1, kind: "message", room: "가족방", sender: "엄마", time: "12:04:40",
            message: "부산 날씨 알려줘", outcome: .completed(milliseconds: 58)
        ),
        BotEvent(
            id: 2, kind: "message", room: "개발팀 단톡방", sender: "서연", time: "12:04:31",
            message: "!날씨", outcome: .failed(reason: "TypeError")
        ),
        BotEvent(
            id: 3, kind: "join", room: "스터디방", sender: "지호", time: "12:03:55",
            message: "입장", outcome: .completed(milliseconds: 12)
        )
    ]
}

#Preview {
    EventLogView(botName: "날씨 알림 봇", summary: .sample, events: BotEvent.samples, actions: BotScreenActions())
}
