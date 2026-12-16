import SwiftUI

struct AnalyticsCharts: View {
    let analysis: TimeAnalysis
    let projects: [Project]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(.analyticsDailyWork).font(.headline).accessibilityAddTraits(.isHeader)
            DailyWorkChart(days: analysis.days, calendar: analysis.calendar, projects: projects)
                .frame(height: 210)

            Text(.analyticsByProject).font(.headline).accessibilityAddTraits(.isHeader)
            let rows = projectRows
            if rows.isEmpty {
                Text(.analyticsNoWork).foregroundStyle(.secondary)
            } else {
                ProjectWorkChart(rows: rows)
                    .frame(height: CGFloat(max(180, rows.count * 32)))
            }
        }
    }

    private var projectRows: [ProjectWorkChart.Row] {
        let projectsByID = Dictionary(projects.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return analysis.projectTotals.filter { $0.value > 0 }.sorted { $0.value > $1.value }.map { id, seconds in
            ProjectWorkChart.Row(id: id, project: projectsByID[id], seconds: seconds)
        }
    }
}
