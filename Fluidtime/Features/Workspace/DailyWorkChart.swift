import Charts
import SwiftUI

struct DailyWorkChart: View {
    let days: [WorkDay]
    let calendar: Calendar
    let projects: [Project]
    @State var hoveredDate: Date?

    var body: some View {
        let byID = Dictionary(projects.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        Chart(days) { day in
            let rows = day.projectTotals.sorted { $0.key < $1.key }.map { id, seconds in
                ProjectWorkChart.Row(id: id, project: byID[id], seconds: seconds)
            }
            ForEach(rows) { row in
                BarMark(
                    x: .value(String(localized: .analyticsDay), day.date, unit: .day),
                    y: .value(String(localized: .analyticsHours), row.seconds / 3600),
                    stacking: .standard
                )
                .foregroundStyle(row.color)
                .accessibilityLabel(Text(day.date, style: .date))
                .accessibilityValue(Text(verbatim: row.name + " " + TrackedTime.clock(row.seconds)))
            }
            // One anchor per day keeps the total and hover target even on days without entries.
            PointMark(
                x: .value(String(localized: .analyticsDay), day.date, unit: .day),
                y: .value(String(localized: .analyticsHours), day.work / 3600)
            )
            .symbolSize(0)
            .accessibilityLabel(Text(day.date, style: .date))
            .accessibilityValue(TrackedTime.clock(day.work))
            .annotation(
                position: .top, spacing: 8,
                overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))
            ) {
                if hoveredDate == day.date {
                    tooltip(day, rows: rows)
                }
            }
            .zIndex(hoveredDate == day.date ? 1 : 0)
        }
        .chartXSelection(value: Binding(get: { hoveredDate }, set: selectDate))
        .onHover {
            if !$0 {
                selectDate(nil)
            }
        }
        .chartYAxisLabel(String(localized: .analyticsHours))
        .environment(\.calendar, calendar)
        .environment(\.timeZone, calendar.timeZone)
    }

    private func tooltip(_ day: WorkDay, rows: [ProjectWorkChart.Row]) -> some View {
        let date = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
        let currentYear = calendar.isDate(day.date, equalTo: .now, toGranularity: .year)
        return ChartDurationTooltip {
            HStack(spacing: 12) {
                Text(day.date, format: currentYear ? date : date.year())
                Spacer(minLength: 0)
                Text(TrackedTime.clock(day.work)).monospacedDigit()
            }
            .fontWeight(.semibold)
            ForEach(rows.reversed()) { row in
                HStack(spacing: 6) {
                    Circle().fill(row.color).frame(width: 7, height: 7)
                    Text(verbatim: row.name).lineLimit(1)
                    if rows.count > 1 {
                        Spacer(minLength: 4)
                        Text(TrackedTime.clock(row.seconds)).monospacedDigit().fixedSize()
                    }
                }
            }
        }
    }

    private func selectDate(_ date: Date?) {
        let day = date.map { calendar.startOfDay(for: $0) }
        if hoveredDate != day {
            hoveredDate = day
        }
    }
}
