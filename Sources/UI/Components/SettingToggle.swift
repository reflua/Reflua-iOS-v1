import SwiftUI

/// 제목과 설명이 있는 44×26 크기의 스위치.
struct SettingToggle: View {
    let title: String
    let detail: String
    @Binding var isOn: Bool
    @Environment(\.usesSettingTypography) private var usesSettingTypography

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Spacing.space4) {
                Text(title)
                    .typography(usesSettingTypography ? .setting : .small, weight: .medium)
                    .foregroundStyle(Color.textPrimary)
                Text(detail)
                    .typography(usesSettingTypography ? .setting : .caption)
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .toggleStyle(RefluaToggleStyle())
    }
}

struct RefluaToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation(.easeOut(duration: 0.15)) { configuration.isOn.toggle() }
        } label: {
            HStack(spacing: Spacing.space8) {
                configuration.label
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Capsule()
                    .fill(configuration.isOn ? Color.bgBrand : Color.borderStrong)
                    .frame(width: 44, height: 26)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle()
                            .fill(Color.bgSurface)
                            .padding(2)
                    }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

#Preview {
    @Previewable @State var isOn = true
    SettingToggle(title: "자동 스크롤", detail: "새 로그가 생기면 맨 아래로 이동해요.", isOn: $isOn)
        .padding(Spacing.space24)
}
