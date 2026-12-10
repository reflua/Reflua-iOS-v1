import SwiftUI

/// 요일별 이벤트와 오류 수를 나란히 보여 주는 막대 차트. 막대를 누르면 그날의 값을 보여 준다.
struct RunTrendChart: View {
    let days: [RunTrend.Day]

    @State private var selectedID: RunTrend.Day.ID?

    private static let eventHeight: CGFloat = 109
    /// 오류는 이벤트보다 훨씬 적어서 따로 낮은 높이에 맞춘다.
    private static let errorHeight: CGFloat = 27

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.space16) {
            HStack(spacing: Spacing.space16) {
                legend("이벤트", color: .chartBar)
                legend("오류", color: .statusError)
            }
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(days) { day in
                    if day.id != days.first?.id {
                        Spacer(minLength: 0)
                    }
                    bar(day)
                }
            }
            .frame(minHeight: 150, alignment: .bottom)

            if let selectedDay {
                selection(selectedDay)
            }
        }
        .padding(20)
        .background(Color.bgBrandSubtle, in: RoundedRectangle(cornerRadius: Radius.radius16))
    }

    private var busiestDay: RunTrend.Day? { days.max { $0.eventCount < $1.eventCount } }
    private var selectedDay: RunTrend.Day? { days.first { $0.id == selectedID } ?? busiestDay }

    private func height(_ count: Int, of maximum: Int?, in height: CGFloat) -> CGFloat {
        guard let maximum, maximum > 0 else { return 0 }
        return height * CGFloat(count) / CGFloat(maximum)
    }

    private func legend(_ title: String, color: Color) -> some View {
        HStack(spacing: Spacing.space8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 8, height: 8)
            Text(title)
                .typography(.setting)
                .foregroundStyle(Color.textSecondary)
        }
        .accessibilityHidden(true)
    }

    private func bar(_ day: RunTrend.Day) -> some View {
        let isSelected = day.id == selectedDay?.id

        return Button {
            selectedID = day.id
        } label: {
            VStack(spacing: Spacing.space8) {
                HStack(alignment: .bottom, spacing: Spacing.space4) {
                    UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4)
                        .fill(isSelected ? Color.bgBrand : Color.chartBar)
                        .frame(
                            width: 14,
                            height: height(day.eventCount, of: busiestDay?.eventCount, in: Self.eventHeight)
                        )
                    UnevenRoundedRectangle(topLeadingRadius: 2, topTrailingRadius: 2)
                        .fill(Color.statusError)
                        .frame(
                            width: 6,
                            height: height(day.errorCount, of: days.map(\.errorCount).max(), in: Self.errorHeight)
                        )
                }
                Text(day.name)
                    .typography(.setting)
                    .foregroundStyle(isSelected ? Color.bgBrand : Color.textTertiary)
            }
            .contentShape(Rectangle().inset(by: -Spacing.space8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(day.name)요일")
        .accessibilityValue("이벤트 \(day.eventCount), 오류 \(day.errorCount)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func selection(_ day: RunTrend.Day) -> some View {
        HStack(spacing: Spacing.space8) {
            Text("\(day.name)요일" + (day.id == busiestDay?.id ? " · 가장 많음" : ""))
                .typography(.setting)
                .foregroundStyle(Color.textSecondary)
            Spacer(minLength: 0)
            Text("이벤트 \(day.eventCount) · 오류 \(day.errorCount)")
                .typography(.setting)
                .foregroundStyle(Color.textPrimary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.horizontal, Spacing.space16)
        .padding(.vertical, Spacing.space12)
        .background(Color.bgSurface, in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }
}
