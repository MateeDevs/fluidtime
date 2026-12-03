import SwiftUI

struct AnalysisPeriodPicker: View {
    @Binding var period: AnalysisPeriod

    var body: some View {
        Menu {
            Picker(.analyticsPeriod, selection: $period) {
                ForEach(AnalysisPeriod.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.inline)
        } label: {
            Label(period.title, systemImage: "calendar")
                .labelStyle(.titleAndIcon)
        }
        .accessibilityValue(Text(period.title))
        .help(.analyticsPeriod)
        .accessibilityLabel(.analyticsPeriod)
    }
}

struct CustomPeriodDates: View {
    @Binding var start: Date
    @Binding var end: Date

    var body: some View {
        AdaptiveControlRow {
            DatePicker(.analyticsFrom, selection: $start, in: ...Date.now, displayedComponents: .date)
            DatePicker(.analyticsThrough, selection: $end, in: ...Date.now, displayedComponents: .date)
        }
    }
}
