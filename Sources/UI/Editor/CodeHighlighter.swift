import UIKit

/// 주석, 문자열, 예약어, 검색어, 오류 위치에 색을 입힌다.
enum CodeHighlighter {
    static func highlight(
        _ storage: NSTextStorage,
        base: [NSAttributedString.Key: Any],
        query: String = "",
        errorRange: NSRange? = nil
    ) {
        let code = storage.string
        storage.beginEditing()
        storage.setAttributes(base, range: NSRange(location: 0, length: storage.length))

        let pattern = #/(?<comment>\/\/.*)|(?<string>"[^"\n]*"|'[^'\n]*'|`[^`]*`)|\b(?:import|from|export|async|await|const|let|var|if|else|for|while|return|function|new)\b/#
        for match in code.matches(of: pattern) {
            let color: UIColor = if match.output.comment != nil {
                .textTertiary
            } else if match.output.string != nil {
                .codeString
            } else {
                .textBrand
            }
            storage.addAttribute(.foregroundColor, value: color, range: NSRange(match.range, in: code))
        }

        if !query.isEmpty {
            for range in code.ranges(of: query) {
                underline(NSRange(range, in: code), color: .textBrand, in: storage)
            }
        }
        if let errorRange {
            underline(errorRange, color: .codeError, in: storage)
        }
        storage.endEditing()
    }

    private static func underline(_ range: NSRange, color: UIColor, in storage: NSTextStorage) {
        storage.addAttributes(
            [.foregroundColor: color, .underlineStyle: NSUnderlineStyle.single.rawValue],
            range: range
        )
    }
}
