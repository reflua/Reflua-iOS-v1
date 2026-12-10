import Foundation

struct ProjectFile: Identifiable, Hashable {
    let id: String
    let name: String
    var detail: String
    /// 폴더가 아니면 nil.
    var children: [ProjectFile]?

    var isFolder: Bool { children != nil }

    var badge: String {
        if isFolder { return "DIR" }
        let fileExtension = (name as NSString).pathExtension
        return fileExtension == "json" ? "{ }" : fileExtension.uppercased()
    }

    static func language(ofFileNamed name: String) -> String {
        switch (name as NSString).pathExtension.lowercased() {
        case "js": "JavaScript"
        case "ts": "TypeScript"
        case "py": "Python"
        case "json": "JSON"
        case "md": "Markdown"
        default: "텍스트"
        }
    }
}

extension ProjectFile {
    /// 시안에 있는 예시 값.
    static let samples = [
        ProjectFile(id: "src", name: "src", detail: "소스 코드 · 4개 항목", children: [
            ProjectFile(id: "src/handlers", name: "handlers", detail: "메시지 처리 · 2개 파일", children: [
                ProjectFile(id: "src/handlers/message.js", name: "message.js", detail: "JavaScript · 1.8KB"),
                ProjectFile(id: "src/handlers/command.js", name: "command.js", detail: "JavaScript · 1.3KB"),
            ]),
            ProjectFile(id: "src/index.js", name: "index.js", detail: "JavaScript · 2.4KB"),
            ProjectFile(id: "src/types.ts", name: "types.ts", detail: "TypeScript · 1.1KB"),
        ]),
        ProjectFile(id: "cache", name: "cache", detail: "0개 항목", children: []),
        ProjectFile(id: "package.json", name: "package.json", detail: "JSON · 860B"),
        ProjectFile(id: "README.md", name: "README.md", detail: "Markdown · 1.2KB"),
    ]
}
