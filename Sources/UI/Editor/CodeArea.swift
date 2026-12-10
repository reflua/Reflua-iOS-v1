import SwiftUI

struct EditorProblem {
    let title: String
    let message: String
    let path: String
    let line: Int
    let column: Int
    /// 오류 줄에서 밑줄을 그을 문자열.
    let underlinedText: String
}

struct CompletionSuggestion {
    let kind: String
    let name: String
    let detail: String
    /// 제안을 띄울 줄 번호.
    let line: Int
}

/// 줄 번호가 있는 코드 표시 영역. 가로와 세로로 스크롤한다.
struct CodeArea: View {
    let code: String
    var query = ""
    var problem: EditorProblem?
    var suggestion: CompletionSuggestion?
    var onAcceptSuggestion: () -> Void = {}

    // 시안은 JetBrains Mono. 글꼴 파일을 추가하면 아래 font만 바꾼다.
    @ScaledMetric(relativeTo: .caption) private var fontSize: CGFloat = 12
    @ScaledMetric(relativeTo: .caption) private var rowHeight: CGFloat = 22
    @ScaledMetric(relativeTo: .caption) private var numberWidth: CGFloat = 26

    private var font: Font { .system(size: fontSize, design: .monospaced) }

    var body: some View {
        GeometryReader { area in
            ScrollView([.horizontal, .vertical]) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(code.components(separatedBy: "\n").enumerated()), id: \.offset) { index, line in
                        row(number: index + 1, line: line)
                    }
                }
                .fixedSize(horizontal: true, vertical: false)
                .frame(minWidth: area.size.width - Spacing.space16, alignment: .leading)
                .padding(Spacing.space8)
                .overlay(alignment: .topLeading) {
                    if let suggestion {
                        suggestionPopup(suggestion, width: area.size.width - 48)
                    }
                }
                .frame(minHeight: area.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize, axes: [.horizontal, .vertical])
            .defaultScrollAnchor(.topLeading)
        }
        .background(Color.codeBackground)
        .clipShape(RoundedRectangle(cornerRadius: Radius.radius12))
    }

    private func row(number: Int, line: String) -> some View {
        let isHighlighted = number == problem?.line
            || number == suggestion?.line
            || (!query.isEmpty && line.contains(query))
        let errorText = number == problem?.line ? problem?.underlinedText : nil

        return HStack(spacing: Spacing.space8) {
            Text(verbatim: "\(number)")
                .foregroundStyle(Color.textTertiary)
                .frame(width: numberWidth, alignment: .trailing)
                .accessibilityHidden(true)
            Text(CodeHighlighter.highlight(line, query: query, errorText: errorText))
        }
        .font(font)
        .lineLimit(1)
        .frame(maxWidth: .infinity, minHeight: rowHeight, maxHeight: rowHeight, alignment: .leading)
        .background(isHighlighted ? Color.codeSelection : .clear)
    }

    private func suggestionPopup(_ suggestion: CompletionSuggestion, width: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.radius12)
        let lineTop = Spacing.space8 + CGFloat(suggestion.line - 1) * rowHeight

        return Button(action: onAcceptSuggestion) {
            HStack(spacing: Spacing.space16) {
                Text(suggestion.kind)
                    .typography(.caption)
                    .foregroundStyle(Color.textBrand)
                VStack(alignment: .leading, spacing: Spacing.space4) {
                    Text(suggestion.name)
                        .typography(.small)
                        .foregroundStyle(Color.textPrimary)
                    Text(suggestion.detail)
                        .typography(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Spacing.space16)
            .padding(.vertical, Spacing.space8)
            .background(Color.bgBrandMuted, in: RoundedRectangle(cornerRadius: Radius.radius8))
            .padding(Spacing.space8)
            .background(Color.bgPage, in: shape)
            .overlay { shape.strokeBorder(Color.borderDefault) }
        }
        .buttonStyle(.plain)
        .frame(width: max(0, width))
        .frame(height: max(0, lineTop - 10), alignment: .bottom)
        .padding(.leading, 40)
    }
}

#Preview {
    CodeArea(code: EditorDocument.sampleCode)
        .frame(height: 340)
        .padding(Spacing.space24)
}
