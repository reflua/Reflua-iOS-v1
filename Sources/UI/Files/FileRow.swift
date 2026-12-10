import SwiftUI

struct FileRow: View {
    let badge: String
    let name: String
    let detail: String
    let onOpen: () -> Void
    let onShowMenu: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onOpen) {
                HStack(spacing: Spacing.space8) {
                    Text(badge)
                        .typography(.caption)
                        .foregroundStyle(Color.textBrand)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(width: 36, height: 36)
                        .background(Color.bgBrandMuted, in: RoundedRectangle(cornerRadius: Radius.radius8))
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: Spacing.space4) {
                        Text(name)
                            .typography(.small)
                            .foregroundStyle(Color.textPrimary)
                        Text(detail)
                            .typography(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.leading, Spacing.space8)
                .frame(minHeight: 72)
                .contentShape(Rectangle())
            }

            Button(action: onShowMenu) {
                Text("⋯")
                    .typography(.large)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.trailing, Spacing.space8)
                    .frame(width: 44, alignment: .trailing)
                    .frame(minHeight: 72)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("\(name) 메뉴")
        }
        .buttonStyle(.plain)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
    }
}

struct FilePathBar: View {
    let path: String

    var body: some View {
        Text(path)
            .typography(.small)
            .foregroundStyle(Color.textBrand)
            .padding(Spacing.space8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius12))
    }
}

#Preview {
    FileRow(badge: "JS", name: "index.js", detail: "JavaScript · 2.4KB", onOpen: {}, onShowMenu: {})
        .padding(Spacing.space24)
}
