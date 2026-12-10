import Foundation

struct EditorDocument: Identifiable {
    let path: String
    let language: String
    var code: String
    var isModified = false

    var id: String { path }
    var name: String { (path as NSString).lastPathComponent }
}

extension EditorDocument {
    /// 시안에 있는 예시 코드.
    static let sampleCode = """
    import { onMessage } from "reflua";
    import { getWeather } from "./weather";

    onMessage(async (message) => {
      const text = message.content;

      if (text === "/weather") {
        const forecast = await getWeather();
        await message.reply(forecast);
      }
    });

    // Ready to receive messages
    """

    static func samples(indexCode: String = sampleCode, isModified: Bool = false) -> [EditorDocument] {
        [
            EditorDocument(path: "src/index.js", language: "JavaScript", code: indexCode, isModified: isModified),
            EditorDocument(
                path: "src/weather.js",
                language: "JavaScript",
                code: "export async function getWeather() {\n  return \"맑음\";\n}"
            ),
            EditorDocument(path: "src/config.ts", language: "TypeScript", code: "export const prefix = \"/\";"),
        ]
    }
}

extension CompletionSuggestion {
    static let sample = CompletionSuggestion(kind: "fn", name: "reply", detail: "현재 입력과 일치하는 제안", line: 9)
}

extension EditorProblem {
    static let sample = EditorProblem(
        title: "구문 오류",
        message: "닫는 괄호 )가 필요해요.",
        path: "src/index.js",
        line: 9,
        column: 33,
        underlinedText: "forecast;"
    )
}
