import SwiftUI
import UIKit

enum PretendardWeight: String {
    case regular = "Pretendard-Regular"
    case medium = "Pretendard-Medium"
    case semiBold = "Pretendard-SemiBold"
    case bold = "Pretendard-Bold"
}

extension Font {
    /// 코드와 로그에 쓰는 고정폭 글꼴.
    static let codeFontName = "JetBrainsMono-Regular"
}

/// Figma 텍스트 스타일. 자간은 글자 크기에 대한 비율이다.
struct Typography {
    let size: CGFloat
    let weight: PretendardWeight
    let lineHeight: CGFloat
    let letterSpacing: CGFloat
    let relativeTo: Font.TextStyle

    static let h2 = Typography(size: 32, weight: .bold, lineHeight: 1.4, letterSpacing: -0.015, relativeTo: .largeTitle)
    static let h3 = Typography(size: 24, weight: .semiBold, lineHeight: 1.4, letterSpacing: -0.01, relativeTo: .title2)
    static let title = Typography(size: 20, weight: .semiBold, lineHeight: 1.4, letterSpacing: 0, relativeTo: .title3)
    static let body1 = Typography(size: 18, weight: .regular, lineHeight: 1.4, letterSpacing: -0.01, relativeTo: .body)
    static let large = Typography(size: 16, weight: .medium, lineHeight: 1.4, letterSpacing: -0.01, relativeTo: .callout)
    static let setting = Typography(size: 16, weight: .medium, lineHeight: 1.375, letterSpacing: 0, relativeTo: .callout)
    static let body2 = Typography(size: 16, weight: .regular, lineHeight: 1.4, letterSpacing: -0.005, relativeTo: .callout)
    static let small = Typography(size: 14, weight: .regular, lineHeight: 1.5, letterSpacing: -0.01, relativeTo: .subheadline)
    static let caption = Typography(size: 12, weight: .regular, lineHeight: 1.4, letterSpacing: 0, relativeTo: .caption)
}

private struct TypographyModifier: ViewModifier {
    private let typography: Typography
    private let fontName: String
    @ScaledMetric private var size: CGFloat

    init(typography: Typography, weight: PretendardWeight?) {
        self.typography = typography
        fontName = (weight ?? typography.weight).rawValue
        _size = ScaledMetric(wrappedValue: typography.size, relativeTo: typography.relativeTo)
    }

    func body(content: Content) -> some View {
        let naturalLineHeight = UIFont(name: fontName, size: size)?.lineHeight ?? size * 1.2
        let extraSpacing = max(0, size * typography.lineHeight - naturalLineHeight)

        content
            .font(.custom(fontName, fixedSize: size))
            .tracking(size * typography.letterSpacing)
            .lineSpacing(extraSpacing)
            .padding(.vertical, extraSpacing / 2)
    }
}

extension EnvironmentValues {
    /// 설정 화면에서는 공통 컴포넌트의 글자를 모두 16pt Medium으로 표시한다.
    @Entry var usesSettingTypography = false
}

extension View {
    func typography(_ typography: Typography, weight: PretendardWeight? = nil) -> some View {
        modifier(TypographyModifier(typography: typography, weight: weight))
    }
}
