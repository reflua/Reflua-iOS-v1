import SwiftUI

/// 한 줄 단위로 주석, 문자열, 예약어에 색을 입힌다.
enum CodeHighlighter {
    static func highlight(_ line: String, query: String = "", errorText: String? = nil) -> AttributedString {
        var result = AttributedString(line)
        result.foregroundColor = .codeText

        let pattern = #/(?<comment>\/\/.*)|(?<string>"[^"]*"|'[^']*'|`[^`]*`)|\b(?:import|from|export|async|await|const|let|var|if|else|for|while|return|function|new)\b/#
        for match in line.matches(of: pattern) {
            let color: Color = if match.output.comment != nil {
                .textTertiary
            } else if match.output.string != nil {
                .codeString
            } else {
                .textBrand
            }
            apply(match.range, in: line, to: &result) { $0.foregroundColor = color }
        }

        if !query.isEmpty {
            for range in line.ranges(of: query) {
                apply(range, in: line, to: &result) {
                    $0.foregroundColor = .textBrand
                    $0.underlineStyle = .single
                }
            }
        }

        if let errorText, let range = line.range(of: errorText) {
            apply(range, in: line, to: &result) {
                $0.foregroundColor = .codeError
                $0.underlineStyle = .single
            }
        }
        return result
    }

    private static func apply(
        _ range: Range<String.Index>,
        in line: String,
        to result: inout AttributedString,
        change: (inout AttributedSubstring) -> Void
    ) {
        let start = line.distance(from: line.startIndex, to: range.lowerBound)
        let length = line.distance(from: range.lowerBound, to: range.upperBound)
        let lower = result.index(result.startIndex, offsetByCharacters: start)
        let upper = result.index(lower, offsetByCharacters: length)
        change(&result[lower..<upper])
    }
}
