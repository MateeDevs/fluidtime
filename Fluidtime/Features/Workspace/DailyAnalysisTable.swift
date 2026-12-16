import SwiftUI

struct DailyAnalysisTable: View {
    let days: [WorkDay]
    let projects: [Project]
    let today: Date
    let calendar: Calendar

    var body: some View {
        let byID = Dictionary(projects.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return List(days.reversed()) { day in
            DailyAnalysisRow(
                day: day,
                projects: byID,
                showsYear: !calendar.isDate(day.date, equalTo: today, toGranularity: .year)
            )
            .padding(.vertical, 12)
            .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .accessibilityLabel(.analyticsDailyDetails)
    }
}
