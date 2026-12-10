import SwiftUI

enum LogLevel: String, CaseIterable, Identifiable {
    case debug = "DEBUG"
    case info = "INFO"
    case warn = "WARN"
    case error = "ERROR"

    var id: Self { self }

    var color: Color {
        switch self {
        case .debug: .textTertiary
        case .info: .bgBrand
        case .warn: .statusWarning
        case .error: .statusError
        }
    }
}

struct LogEntry: Identifiable {
    let id: Int
    let time: String
    let level: LogLevel
    let message: String
}

extension LogEntry {
    static let samples = make([
        ("12:04:10", .info, "봇을 시작했어요 (Node 20.11)"),
        ("12:04:10", .debug, "config loaded: rooms=3"),
        ("12:04:12", .info, "Worker 연결됨 · w-01"),
        ("12:04:21", .info, "onMessage ← 개발팀 단톡방"),
        ("12:04:21", .debug, "fetch weather?city=서울"),
        ("12:04:22", .info, "reply → \"서울 12°C, 맑음\""),
        ("12:04:30", .warn, "응답 지연 1,240ms"),
        ("12:04:31", .error, "TypeError: Cannot read 'text'"),
        ("12:04:40", .info, "onMessage ← 가족방"),
        ("12:04:41", .info, "reply → \"부산 15°C, 흐림\""),
        ("12:04:52", .debug, "heap 42.1MB / 128MB"),
        ("12:05:03", .info, "onMessage ← 개발팀 단톡방"),
        ("12:05:03", .info, "reply → \"!도움말 목록\"")
    ])

    static let timeoutSamples = make([
        ("12:04:30", .warn, "fetch timeout 1,240ms"),
        ("12:06:12", .error, "fetch timeout · 재시도 3회 실패"),
        ("12:09:47", .warn, "Worker timeout · 재연결 중")
    ])

    static func make(_ rows: [(String, LogLevel, String)]) -> [LogEntry] {
        rows.enumerated().map { LogEntry(id: $0.offset, time: $0.element.0, level: $0.element.1, message: $0.element.2) }
    }
}
