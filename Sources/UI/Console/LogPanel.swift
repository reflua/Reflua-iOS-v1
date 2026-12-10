import SwiftUI

struct LogPanel: View {
    let entries: [LogEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space8) {
            ForEach(entries) { entry in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.space8) {
                    Text(entry.time)
                        .logFont()
                        .foregroundStyle(Color.textMuted)
                    Text(entry.level.rawValue)
                        .logFont()
                        .foregroundStyle(entry.level.color)
                    Text(entry.message)
                        .typography(.caption)
                        .foregroundStyle(Color.logText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .surfaceCard()
    }
}

extension View {
    /// 시각과 코드 위치에 쓰는 12pt 고정폭 글꼴.
    func logFont() -> some View {
        font(.custom(Font.codeFontName, size: 12, relativeTo: .caption))
    }
}

#Preview {
    LogPanel(entries: LogEntry.samples)
        .padding(Spacing.space24)
}
