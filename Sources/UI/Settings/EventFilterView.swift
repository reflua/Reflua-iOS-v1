import SwiftUI

struct ChatRoom: Identifiable {
    let id: String
    let name: String
    let memberCount: Int

    /// 시안에 있는 예시 값.
    static let samples = [
        ChatRoom(id: "dev", name: "개발팀 단톡방", memberCount: 24),
        ChatRoom(id: "family", name: "가족방", memberCount: 5),
        ChatRoom(id: "study", name: "스터디방", memberCount: 8)
    ]
}

struct EventFilter {
    enum Event: String, CaseIterable, Identifiable {
        case message = "메시지 수신"
        case join = "입장"
        case leave = "퇴장"
        case delete = "메시지 삭제"

        var id: Self { self }
    }

    enum RoomScope: String, CaseIterable {
        case all = "모든 채팅방"
        case selected = "선택한 방만"
    }

    var events: Set<Event> = [.message, .join]
    var roomScope = RoomScope.selected
    var roomIDs: Set<ChatRoom.ID> = []

    static let sample = EventFilter(roomIDs: Set(ChatRoom.samples.map(\.id)))
}

struct EventFilterView: View {
    let rooms: [ChatRoom]
    let actions: BotScreenActions
    let onSave: (EventFilter) -> Void

    @State private var filter: EventFilter

    init(filter: EventFilter, rooms: [ChatRoom], actions: BotScreenActions, onSave: @escaping (EventFilter) -> Void) {
        self.rooms = rooms
        self.actions = actions
        self.onSave = onSave
        _filter = State(initialValue: filter)
    }

    var body: some View {
        SettingScreen(title: "이벤트 · 채팅방 필터", actions: actions) {
            SettingSection(title: "구독할 이벤트") {
                SettingList(items: EventFilter.Event.allCases) { event in
                    SettingChoiceRow(
                        mark: .checkbox,
                        title: event.rawValue,
                        isSelected: filter.events.contains(event)
                    ) {
                        filter.events.formSymmetricDifference([event])
                    }
                }
            }

            VStack(alignment: .leading, spacing: Spacing.space8) {
                Text("처리할 채팅방")
                    .typography(.setting)
                    .foregroundStyle(Color.textTertiary)
                    .accessibilityAddTraits(.isHeader)
                RefluaSegmentedControl(
                    options: EventFilter.RoomScope.allCases,
                    selection: filter.roomScope,
                    title: { $0.rawValue },
                    onSelect: { filter.roomScope = $0 }
                )
            }

            if filter.roomScope == .selected {
                SettingSection {
                    SettingList(items: rooms) { room in
                        SettingChoiceRow(
                            mark: .checkbox,
                            title: room.name,
                            detail: "\(room.memberCount)명",
                            isSelected: filter.roomIDs.contains(room.id)
                        ) {
                            filter.roomIDs.formSymmetricDifference([room.id])
                        }
                    }
                }
            }
        } footer: {
            Button("저장") { onSave(filter) }
                .buttonStyle(.refluaPrimary)
        }
    }
}

#Preview {
    EventFilterView(filter: .sample, rooms: ChatRoom.samples, actions: BotScreenActions()) { _ in }
}
