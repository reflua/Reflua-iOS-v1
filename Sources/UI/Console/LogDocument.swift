import SwiftUI
import UniformTypeIdentifiers

/// 로그를 .txt 파일로 내보낼 때 쓰는 문서.
struct LogDocument: FileDocument {
    static let readableContentTypes = [UTType.plainText]

    let text: String

    init(text: String) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        text = String(decoding: configuration.file.regularFileContents ?? Data(), as: UTF8.self)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}
