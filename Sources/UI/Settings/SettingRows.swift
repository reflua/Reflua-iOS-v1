import SwiftUI

/// 이름표와 카드로 묶은 설정 항목들.
struct SettingSection<Content: View>: View {
    var title: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            if let title {
                Text(title)
                    .typography(.setting)
                    .foregroundStyle(Color.textTertiary)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 0) { content }
                .padding(.horizontal, 20)
                .padding(.vertical, Spacing.space4)
                .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
        }
    }
}

struct SettingDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.bgBrandMuted)
            .frame(height: 1)
    }
}

/// 항목 사이마다 구분선을 넣는 목록.
struct SettingList<Item: Identifiable, Row: View>: View {
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        ForEach(items) { item in
            if item.id != items.first?.id {
                SettingDivider()
            }
            row(item)
        }
    }
}

/// 제목과 설명.
struct SettingLabel: View {
    let title: String
    var detail: String?
    var detailColor = Color.textTertiary

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space4) {
            Text(title)
                .typography(.setting)
                .foregroundStyle(Color.textPrimary)
            if let detail {
                Text(detail)
                    .typography(.setting)
                    .foregroundStyle(detailColor)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// 현재 값을 보여 준다. 동작이 있으면 화살표가 붙고 누를 수 있다.
struct SettingValueRow: View {
    let title: String
    let value: String
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(.plain)
        } else {
            row
                .accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        HStack(spacing: Spacing.space8) {
            Text(title)
                .typography(.setting)
                .foregroundStyle(Color.textPrimary)
            Spacer(minLength: 0)
            Text(value)
                .typography(.setting)
                .foregroundStyle(Color.textTertiary)
                .lineLimit(1)
            if action != nil {
                Image(.chevronSmall)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, Spacing.space16)
        .contentShape(Rectangle())
    }
}

/// 라디오 버튼이나 체크박스로 고르는 항목.
struct SettingChoiceRow: View {
    enum Mark {
        case radio
        case checkbox
    }

    let mark: Mark
    let title: String
    var detail: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.space12) {
                image
                    .accessibilityHidden(true)
                SettingLabel(title: title, detail: detail)
            }
            .padding(.vertical, Spacing.space16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var image: Image {
        switch mark {
        case .radio: Image(isSelected ? .radioOn : .radioOff)
        case .checkbox: Image(isSelected ? .checkboxOn : .checkboxOff)
        }
    }
}

/// 빼기와 더하기 버튼으로 값을 바꾸는 항목.
struct SettingStepperRow: View {
    let title: String
    var detail: String?
    let unit: String
    let range: ClosedRange<Int>
    var step = 1
    @Binding var value: Int

    var body: some View {
        HStack(spacing: Spacing.space12) {
            SettingLabel(title: title, detail: detail)
            button("−", isEnabled: value > range.lowerBound) { change(by: -step) }
            Text("\(value)\(unit)")
                .typography(.setting)
                .foregroundStyle(Color.textPrimary)
                .fixedSize()
            button("+", isEnabled: value < range.upperBound) { change(by: step) }
        }
        .padding(.vertical, Spacing.space16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(value)\(unit)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change(by: step)
            case .decrement: change(by: -step)
            @unknown default: break
            }
        }
    }

    private func change(by amount: Int) {
        value = min(max(value + amount, range.lowerBound), range.upperBound)
    }

    private func button(_ title: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .typography(.setting)
                .foregroundStyle(Color.textSecondary)
                .frame(width: 32, height: 32)
                .background(Color.bgSurface, in: RoundedRectangle(cornerRadius: Radius.radius8))
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.radius8).strokeBorder(Color.borderDefault)
                }
                .contentShape(Rectangle().inset(by: -6))
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1 : 0.5)
        .disabled(!isEnabled)
    }
}

/// 오른쪽에 붙는 글자 버튼.
struct SettingTextButton: View {
    let title: String
    var color = Color.bgBrand
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .typography(.setting)
                .foregroundStyle(color)
                .fixedSize()
                .contentShape(Rectangle().inset(by: -Spacing.space8))
        }
        .buttonStyle(.plain)
    }
}

/// 이름표 없이 바로 입력하는 검색창. 검색어가 있으면 지우기 버튼이 나온다.
struct SettingSearchField: View {
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: Spacing.space8) {
            TextField(placeholder, text: $text, prompt: Text(placeholder).foregroundStyle(Color.textMuted))
                .typography(.setting)
                .foregroundStyle(Color.textPrimary)
                .tint(Color.bgBrand)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !text.isEmpty {
                SettingTextButton(title: "지우기", color: .textTertiary) { text = "" }
            }
        }
        .padding(.horizontal, Spacing.space16)
        .frame(minHeight: 52)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
        .keepsKeyboardOnTap()
    }
}
