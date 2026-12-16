import ComposableArchitecture
import SwiftUI

@ViewAction(for: WorkspaceFeature.self)
struct AnalyticsView: View {
    @Bindable var store: StoreOf<WorkspaceFeature>
    let earnings: StoreOf<EarningsFeature>
    let data: SessionData
    let preferences: WorkspacePreferences
    let tab: WorkspaceFeature.Tab

    var body: some View {
        TimelineView(.periodic(from: store.tab == tab ? .now : .distantFuture, by: 1)) { context in
            let date = store.tab == tab ? context.date : Date.now
            let analysis = store.state.analysis(data, at: date, lunchWindow: preferences.lunchWindow)
            VStack(alignment: .leading, spacing: 12) {
                if store.analysisPeriod == .custom {
                    CustomPeriodDates(start: $store.customStart, end: $store.customEnd)
                        .padding([.horizontal, .top], 16)
                }
                Group {
                    if data.lastSynced == nil {
                        ContentUnavailableView {
                            Label(.analyticsUnavailable, systemImage: "arrow.clockwise")
                        }
                    } else {
                        switch tab {
                        case .overview:
                            OverviewSummaryView(store: store, earnings: earnings, data: data,
                                                preferences: preferences, analysis: analysis, now: date)
                        case .analysis:
                            OverviewTrendsView(store: store, data: data, preferences: preferences,
                                               analysis: analysis, now: date)
                        case .daily:
                            DailyAnalysisTable(
                                days: analysis.days,
                                projects: data.projects,
                                today: date,
                                calendar: store.calendar
                            )
                            .environment(\.timeZone, store.calendar.timeZone)
                        default:
                            EmptyView()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
