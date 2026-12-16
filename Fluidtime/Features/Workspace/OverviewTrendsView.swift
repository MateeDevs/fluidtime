import ComposableArchitecture
import SwiftUI

@ViewAction(for: WorkspaceFeature.self)
struct OverviewTrendsView: View {
    @Bindable var store: StoreOf<WorkspaceFeature>
    let data: SessionData
    let preferences: WorkspacePreferences
    let analysis: TimeAnalysis
    let now: Date
    @Environment(\.locale) private var locale

    var body: some View {
        let averages = analysis.averages(basis: store.averageBasis, calendar: store.calendar)
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 16) {
                    AdaptiveControlRow {
                        InfoLabel(title: .analyticsAverages, explanation: .analyticsAverageHelp)
                            .font(.headline).accessibilityAddTraits(.isHeader)
                        Text(.analyticsAverageOver)
                        Picker(.analyticsAverageOver, selection: $store.averageBasis) {
                            ForEach(AverageDayBasis.allCases, id: \.self) { Text($0.title).tag($0) }
                        }
                        .labelsHidden()
                        .accessibilityLabel(.analyticsAverageOver)
                        .fixedSize(horizontal: true, vertical: false)
                    }
                    MetricGrid {
                        metric(.analyticsAverageDay, averages.day)
                        metric(.analyticsAverageWeek, averages.week)
                        metric(.analyticsAverageMonth, averages.month)
                        metric(.analyticsAverageLunch, averages.lunchTime)
                    }
                    HStack(spacing: 12) {
                        MetricView(title: .analyticsAverageStart, value: clockTime(averages.firstStart))
                        MetricView(title: .analyticsAverageEnd, value: clockTime(averages.lastEnd))
                    }
                    Text(.analyticsAverageTimesHelp)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(alignment: .leading, spacing: 12) {
                    InfoLabel(title: .analyticsWorkTime, explanation: .analyticsComparisonHelp)
                        .font(.headline).accessibilityAddTraits(.isHeader)
                    comparison
                }
                AnalyticsCharts(analysis: analysis, projects: data.projects)
            }.padding(20)
        }
    }

    private func clockTime(_ seconds: TimeInterval?) -> String {
        guard let seconds else { return String(localized: .durationUnavailable) }
        // The average already represents account-local clock time. Avoid applying another time zone offset.
        return Date(timeIntervalSinceReferenceDate: (seconds / 60).rounded() * 60)
            .formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: locale, timeZone: .gmt))
    }

    private var comparison: some View {
        let previous = store.state.previousAnalysis(data, at: now, lunchWindow: preferences.lunchWindow)
        return HStack(alignment: .top, spacing: 12) {
            MetricView(title: store.analysisPeriod.title, value: TrackedTime.clock(analysis.work))
            MetricView(title: store.analysisPeriod == .month ? .analyticsPreviousMonthToDate : .analyticsPreviousWork,
                       value: TrackedTime.clock(previous.work))
            MetricView(title: .analyticsChange, value: previous.work > 0
                ? (analysis.work / previous.work - 1).formatted(.percent.precision(.fractionLength(0)))
                : String(localized: .durationUnavailable))
        }
    }

    private func metric(_ title: LocalizedStringResource, _ seconds: TimeInterval) -> some View {
        MetricView(title: title, value: TrackedTime.clock(seconds))
    }
}
