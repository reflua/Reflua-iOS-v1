import SwiftUI

struct SimulatedEvent {
    enum Kind: String, CaseIterable {
        case message = "메시지 수신 (message)"
        case join = "입장 (join)"
    }

    var kind = Kind.message
    var room: String
    var sender = ""
    var message = ""
    var isGroupRoom = true

    static let sample = SimulatedEvent(room: "개발팀 단톡방", sender: "민준", message: "!날씨 서울")
}

struct EventSimulatorView: View {
    let rooms: [String]
    let actions: BotScreenActions
    let onRun: (SimulatedEvent) -> Void

    @State private var event: SimulatedEvent
    @FocusState private var isMessageFocused: Bool

    init(
        event: SimulatedEvent,
        rooms: [String],
        actions: BotScreenActions,
        onRun: @escaping (SimulatedEvent) -> Void
    ) {
        self.rooms = rooms
        self.actions = actions
        self.onRun = onRun
        _event = State(initialValue: event)
    }

    var body: some View {
        FormScreen(
            title: "이벤트 시뮬레이터",
            heading: "모의 이벤트로 시험해요",
            detail: "실제로 메시지를 보내지 않고 스크립트를 실행해요.",
            actions: actions
        ) {
            FormPicker(
                label: "이벤트 종류",
                options: SimulatedEvent.Kind.allCases,
                title: { $0.rawValue },
                selection: $event.kind
            )
            FormPicker(label: "채팅방", options: rooms, title: { $0 }, selection: $event.room)
            FormTextField(label: "보낸 사람", text: $event.sender)
                .submitLabel(.next)
                .onSubmit { isMessageFocused = true }
            FormTextField(label: "메시지", text: $event.message)
                .focused($isMessageFocused)
                .submitLabel(.done)
            SettingToggle(
                title: "단체 채팅방으로 보내기",
                detail: "그룹 채팅방 이벤트로 시험해요.",
                isOn: $event.isGroupRoom
            )
        } footer: {
            Button("시뮬레이션 실행") { onRun(event) }
                .buttonStyle(.refluaPrimary)
        }
    }
}

#Preview {
    EventSimulatorView(
        event: .sample,
        rooms: ["개발팀 단톡방", "가족방", "스터디방"],
        actions: BotScreenActions()
    ) { _ in }
}
