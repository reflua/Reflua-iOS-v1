import SwiftUI

struct RefluaButtonStyle: ButtonStyle {
    enum Variant {
        case primary
        case outline
    }

    let variant: Variant
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.radius8)

        configuration.label
            .typography(.small)
            .foregroundStyle(variant == .primary ? Color.textOnBrand : Color.textPrimary)
            .padding(.horizontal, Spacing.space24)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(variant == .primary ? Color.bgBrand : Color.bgSurface, in: shape)
            .overlay {
                if variant == .outline {
                    shape.strokeBorder(Color.borderStrong)
                }
            }
            .contentShape(shape)
            .compositingGroup()
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.5)
    }
}

extension ButtonStyle where Self == RefluaButtonStyle {
    static var refluaPrimary: RefluaButtonStyle { RefluaButtonStyle(variant: .primary) }
    static var refluaOutline: RefluaButtonStyle { RefluaButtonStyle(variant: .outline) }
}

#Preview {
    VStack {
        Button("로그인") {}.buttonStyle(.refluaPrimary)
        Button("인증 다시 요청") {}.buttonStyle(.refluaOutline)
    }
    .padding(Spacing.space24)
}
