import Charts
import SwiftUI

struct ProjectWorkChart: View {
    let rows: [Row]
    @State private var hoveredProjectID: String?

    struct Row: Identifiable {
        let id: String
        let name: String
        let color: Color
        let seconds: TimeInterval

        init(id: String, project: Project?, seconds: TimeInterval) {
            self.id = id
            name = project?.name ?? String(localized: id.isEmpty ? .noProject : .unavailableProject)
            color = Color(projectHex: project?.color)
            self.seconds = seconds
        }
    }

    @ScaledMetric(relativeTo: .caption) private var labelWidth: CGFloat = 110

    var body: some View {
        Chart(rows) { row in
            BarMark(
                x: .value(String(localized: .analyticsHours), row.seconds / 3600),
                y: .value(String(localized: .project), row.id)
            )
            .foregroundStyle(row.color)
            .annotation(position: .leading, alignment: .center, spacing: 6) {
                Text(verbatim: row.name).font(.caption).foregroundStyle(.secondary)
                    .lineLimit(1).frame(width: labelWidth, alignment: .trailing)
                    .accessibilityHidden(true)
            }
            .accessibilityLabel(row.name)
            .accessibilityValue(TrackedTime.clock(row.seconds))
            .annotation(
                position: .trailing,
                spacing: 8,
                overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))
            ) {
                if hoveredProjectID == row.id {
                    ChartDurationTooltip {
                        Text(verbatim: row.name).lineLimit(2)
                        Text(TrackedTime.clock(row.seconds)).font(.headline.monospacedDigit())
                    }
                }
            }
            .zIndex(hoveredProjectID == row.id ? 1 : 0)
        }
        .chartYSelection(value: $hoveredProjectID)
        .onHover {
            if !$0 {
                hoveredProjectID = nil
            }
        }
        .chartXScale(domain: 0 ... max(1, (rows.map(\.seconds).max() ?? 0) / 3600))
        .chartYAxis(.hidden)
        .chartXAxisLabel(String(localized: .analyticsHours))
        .padding(.leading, labelWidth + 6)
    }
}
