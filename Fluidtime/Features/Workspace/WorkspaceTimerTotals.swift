import ComposableArchitecture
import SwiftUI

struct WorkspaceTimerTotals: View {
    let store: StoreOf<AppFeature>

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let totals = store.data.totals(at: context.date)
            let month = store.data.total(in: .month, at: context.date)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 12) {
                    cells(today: totals.today, week: totals.week, month: month, now: context.date)
                }
                VStack(alignment: .leading, spacing: 8) {
                    cells(today: totals.today, week: totals.week, month: month, now: context.date)
                }
            }
        }
    }

    @ViewBuilder
    private func cells(today: TimeInterval, week: TimeInterval, month: TimeInterval, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            total(.today, value: today)
            WorkFinishCaption(data: store.data, targetHours: store.preferences.workspace.dailyGoalHours,
                              tracked: today, now: now)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        total(.thisWeek, value: week)
        total(.analyticsThisMonth, value: month)
    }

    private func total(_ title: LocalizedStringResource, value: TimeInterval) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(store.lastSynced == nil ? String(localized: .durationUnavailable) : TrackedTime.clock(value))
                .font(.system(.title3, design: .rounded).weight(.medium).monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
