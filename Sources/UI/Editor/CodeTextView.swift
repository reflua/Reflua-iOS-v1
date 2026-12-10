import SwiftUI
import UIKit

/// 줄 번호와 코드를 함께 스크롤하는 입력 영역.
struct CodeTextView: UIViewRepresentable {
    struct Style: Equatable {
        var fontSize: CGFloat
        var rowHeight: CGFloat
        var numberWidth: CGFloat
        var query = ""
        var errorLine: Int?
        var errorText: String?
        var suggestionLine: Int?
    }

    @Binding var code: String
    let style: Style

    func makeCoordinator() -> Coordinator { Coordinator(code: $code) }

    func makeUIView(context: Context) -> CodeScrollView {
        let view = CodeScrollView(style: style)
        view.textView.delegate = context.coordinator
        view.textView.text = code
        view.refresh()
        return view
    }

    func updateUIView(_ view: CodeScrollView, context: Context) {
        context.coordinator.code = $code
        view.style = style
        view.setCode(code)
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var code: Binding<String>

        init(code: Binding<String>) { self.code = code }

        func textViewDidChange(_ textView: UITextView) {
            (textView.superview as? CodeScrollView)?.refresh()
            code.wrappedValue = textView.text
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            (textView.superview as? CodeScrollView)?.scrollToCaret()
        }
    }
}

final class CodeScrollView: UIScrollView {
    let textView = UITextView()
    var style: CodeTextView.Style {
        didSet { if style != oldValue { refresh() } }
    }

    private let numberView = UITextView()
    private var rowBackgrounds: [UIView] = []
    private var codeSize = CGSize.zero

    init(style: CodeTextView.Style) {
        self.style = style
        super.init(frame: .zero)

        for view in [textView, numberView] {
            view.isScrollEnabled = false
            view.backgroundColor = .clear
            view.textContainer.lineFragmentPadding = 0
        }
        textView.tintColor = .bgBrand
        textView.autocapitalizationType = .none
        textView.autocorrectionType = .no
        textView.spellCheckingType = .no
        textView.smartQuotesType = .no
        textView.smartDashesType = .no
        textView.smartInsertDeleteType = .no
        textView.accessibilityLabel = "코드"
        textView.inputAccessoryView = makeKeyboardBar()

        numberView.isUserInteractionEnabled = false
        numberView.accessibilityElementsHidden = true
        addSubview(numberView)
        addSubview(textView)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(scrollToCaret),
            name: UIResponder.keyboardDidShowNotification,
            object: nil
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:)는 지원하지 않습니다.") }

    func setCode(_ code: String) {
        guard textView.text != code else { return }
        textView.text = code
        refresh()
    }

    /// 한글을 조합하는 동안에는 글자 속성을 바꾸지 않아야 입력이 끊기지 않는다.
    func refresh() {
        let base = attributes(color: .codeText)
        let textInset = UIEdgeInsets(top: (style.rowHeight - font.lineHeight) / 2, left: 0, bottom: 0, right: 0)
        textView.textContainerInset = textInset
        numberView.textContainerInset = textInset
        if textView.markedTextRange == nil {
            CodeHighlighter.highlight(textView.textStorage, base: base, query: style.query, errorRange: errorRange)
            textView.typingAttributes = base
        }

        let lines = textView.text.components(separatedBy: "\n")
        numberView.attributedText = NSAttributedString(
            string: (1...lines.count).map(String.init).joined(separator: "\n"),
            attributes: attributes(color: .textTertiary, alignment: .right)
        )

        let widest = NSAttributedString(string: textView.text, attributes: base)
            .boundingRect(with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude),
                          options: .usesLineFragmentOrigin, context: nil).width
        // 마지막 글자 뒤의 커서와 조합 중인 글자가 줄바꿈되지 않도록 여유를 둔다.
        codeSize = CGSize(
            width: ceil(widest) + style.fontSize * 2,
            height: CGFloat(lines.count) * style.rowHeight
        )

        updateRowBackgrounds(lines)
        setNeedsLayout()
        layoutIfNeeded()
    }

    /// 코드 영역과 바깥 화면을 함께 움직여 커서가 키보드에 가려지지 않게 한다.
    @objc func scrollToCaret() {
        guard textView.isFirstResponder, let range = textView.selectedTextRange else { return }
        layoutIfNeeded()
        let caret = textView.caretRect(for: range.end)
        guard !caret.isNull, !caret.isInfinite else { return }
        let target = caret.insetBy(dx: -Spacing.space16, dy: -Spacing.space8)
        scrollRectToVisible(convert(target, from: textView), animated: false)

        var ancestor = superview
        while let view = ancestor {
            if let scrollView = view as? UIScrollView {
                scrollView.scrollRectToVisible(scrollView.convert(target, from: textView), animated: false)
            }
            ancestor = view.superview
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let inset = Spacing.space8
        let codeX = inset + style.numberWidth + Spacing.space8
        let size = CGSize(
            width: max(codeSize.width, bounds.width - codeX - inset),
            height: max(codeSize.height, bounds.height - inset * 2)
        )
        let codeFrame = CGRect(origin: CGPoint(x: codeX, y: inset), size: size)
        if textView.frame != codeFrame { textView.frame = codeFrame }
        numberView.frame = CGRect(x: inset, y: inset, width: style.numberWidth, height: codeSize.height)

        let newContentSize = CGSize(width: codeFrame.maxX + inset, height: codeFrame.maxY + inset)
        if contentSize != newContentSize { contentSize = newContentSize }
        for row in rowBackgrounds {
            row.frame = CGRect(
                x: inset,
                y: inset + CGFloat(row.tag) * style.rowHeight,
                width: newContentSize.width - inset * 2,
                height: style.rowHeight
            )
        }
    }

    private func updateRowBackgrounds(_ lines: [String]) {
        rowBackgrounds.forEach { $0.removeFromSuperview() }
        rowBackgrounds = lines.enumerated().compactMap { index, line in
            let number = index + 1
            guard number == style.errorLine || number == style.suggestionLine
                || (!style.query.isEmpty && line.contains(style.query)) else { return nil }
            let row = UIView()
            row.tag = index
            row.backgroundColor = .codeSelection
            row.isUserInteractionEnabled = false
            insertSubview(row, at: 0)
            return row
        }
    }

    private var errorRange: NSRange? {
        guard let line = style.errorLine, let text = style.errorText else { return nil }
        let lines = textView.text.components(separatedBy: "\n")
        guard lines.indices.contains(line - 1) else { return nil }
        let range = (lines[line - 1] as NSString).range(of: text)
        guard range.location != NSNotFound else { return nil }
        let start = lines[..<(line - 1)].reduce(0) { $0 + $1.utf16.count + 1 }
        return NSRange(location: start + range.location, length: range.length)
    }

    private var font: UIFont {
        UIFont(name: Font.codeFontName, size: style.fontSize)
            ?? .monospacedSystemFont(ofSize: style.fontSize, weight: .regular)
    }

    private func attributes(color: UIColor, alignment: NSTextAlignment = .left) -> [NSAttributedString.Key: Any] {
        // 한글처럼 다른 글꼴로 그리는 글자가 있어도 줄 높이를 같게 유지한다.
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = font.lineHeight
        paragraph.maximumLineHeight = font.lineHeight
        paragraph.lineSpacing = style.rowHeight - font.lineHeight
        paragraph.alignment = alignment
        return [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph,
        ]
    }

    private func makeKeyboardBar() -> UIToolbar {
        let bar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
        let done = UIBarButtonItem(title: "완료", primaryAction: UIAction(title: "완료") { [weak self] _ in
            self?.textView.resignFirstResponder()
        })
        done.tintColor = .bgBrand
        bar.items = [.flexibleSpace(), done]
        bar.sizeToFit()
        return bar
    }
}
