import Foundation

enum BotLanguage: String, CaseIterable, Identifiable {
    case javaScript = "JavaScript"
    case typeScript = "TypeScript"
    case python = "Python"

    var id: Self { self }

    init?(fileExtension: String) {
        switch fileExtension.lowercased() {
        case "js": self = .javaScript
        case "ts": self = .typeScript
        case "py": self = .python
        default: return nil
        }
    }
}

struct Bot: Identifiable, Hashable {
    let id: String
    var name: String
    var summary: String
    var language: BotLanguage
    let lastRun: String
    var isRunning: Bool

    var statusTitle: String { isRunning ? "실행 중" : "중지됨" }
}

extension Bot {
    /// 시안에 있는 예시 값.
    static let samples = [
        Bot(id: "weather", name: "날씨 알림 봇", summary: "매일 아침 날씨를 알려주는 봇",
            language: .javaScript, lastRun: "2분 전", isRunning: true),
        Bot(id: "attendance", name: "출석 체크 봇", summary: "채팅방 출석을 기록해요",
            language: .python, lastRun: "2분 전", isRunning: false),
        Bot(id: "notice", name: "공지 전송 봇", summary: "정해진 시간에 공지를 보내요",
            language: .typeScript, lastRun: "2분 전", isRunning: false),
    ]
}
