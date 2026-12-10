import SwiftUI

struct RefluaButtonStyle: ButtonStyle {
    enum Variant {
        case primary
        case outline
        case ghost
    }

    let variant: Variant
    var minHeight: CGFloat = 48
    var horizontalPadding = Spacing.space24
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.usesSettingTypography) private var usesSettingTypography

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.radius8)

        configuration.label
            .typography(usesSettingTypography ? .setting : .small)
            .foregroundStyle(foreground)
            .padding(.horizontal, horizontalPadding)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(background, in: shape)
            .overlay {
                if variant == .outline {
                    shape.strokeBorder(Color.borderStrong)
                }
            }
            .contentShape(shape)
            .compositingGroup()
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.5)
    }

    private var foreground: Color {
        switch variant {
        case .primary: .textOnBrand
        case .outline: .textPrimary
        case .ghost: .textSecondary
        }
    }

    private var background: Color {
        switch variant {
        case .primary: .bgBrand
        case .outline: .bgSurface
        case .ghost: .clear
        }
    }
}

extension ButtonStyle where Self == RefluaButtonStyle {
    static var refluaPrimary: RefluaButtonStyle { RefluaButtonStyle(variant: .primary) }
    static var refluaOutline: RefluaButtonStyle { RefluaButtonStyle(variant: .outline) }

    /// 높이 40의 작은 버튼.
    static func refluaCompact(_ variant: RefluaButtonStyle.Variant) -> RefluaButtonStyle {
        RefluaButtonStyle(variant: variant, minHeight: 40, horizontalPadding: Spacing.space16)
    }
}

#Preview {
    VStack {
        Button("로그인") {}.buttonStyle(.refluaPrimary)
        Button("인증 다시 요청") {}.buttonStyle(.refluaOutline)
    }
    .padding(Spacing.space24)
}
