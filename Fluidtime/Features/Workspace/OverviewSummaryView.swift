import ComposableArchitecture
import SwiftUI

@ViewAction(for: WorkspaceFeature.self)
struct OverviewSummaryView: View {
    @Bindable var store: StoreOf<WorkspaceFeature>
    let earnings: StoreOf<EarningsFeature>
    let data: SessionData
    let preferences: WorkspacePreferences
    let analysis: TimeAnalysis
    let now: Date

    var body: some View {
        let today = analysis(.day, at: now)
        let week = analysis(.weekOfYear, at: now)
        let month = analysis(.month, at: now).work
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                selectedPeriod
                if preferences.earningsEnabled {
                    EarningsOverviewSection(store: earnings, workspace: store, analysis: analysis,
                                            today: today, isSynced: data.lastSynced != nil)
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text(.analyticsCurrentTotals).font(.headline).accessibilityAddTraits(.isHeader)
                    MetricGrid {
                        metric(.analyticsTodayWork, today.work)
                        metric(.analyticsWeekWork, week.work)
                        metric(.analyticsMonthWork, month)
                        metric(.analyticsTodayAtWork, today.timeAtWork)
                    }
                }
                goals(today: today.work, week: week.work, month: month)
                if analysis.days.count > 1 {
                    Text(.analyticsDailyWork).font(.headline).accessibilityAddTraits(.isHeader)
                    DailyWorkChart(days: analysis.days, calendar: analysis.calendar, projects: data.projects)
                        .frame(height: 160)
                }
            }
            .padding(20)
        }
    }

    private var selectedPeriod: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 24) {
                trackedWork
                breakdown
            }
            VStack(alignment: .leading, spacing: 12) {
                trackedWork
                breakdown
            }
        }
    }

    private var trackedWork: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(store.analysisPeriod.title).font(.headline).accessibilityAddTraits(.isHeader)
            InfoLabel(title: .analyticsWorkTime, explanation: .analyticsWorkHelp).foregroundStyle(.secondary)
            Text(TrackedTime.clock(analysis.work))
                .font(.largeTitle.weight(.semibold).monospacedDigit())
                .foregroundStyle(.tint)
                .fixedSize()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var breakdown: some View {
        Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 10) {
            duration(.analyticsTimeAtWork, analysis.timeAtWork, .analyticsAttendanceHelp)
            duration(.analyticsLunchTime, analysis.lunch, .analyticsLunchHelp)
            duration(.analyticsUntrackedGaps, analysis.gaps, .analyticsGapsHelp)
        }
    }

    private func duration(
        _ title: LocalizedStringResource, _ value: TimeInterval, _ help: LocalizedStringResource
    ) -> some View {
        GridRow {
            InfoLabel(title: title, explanation: help).foregroundStyle(.secondary)
            Text(TrackedTime.clock(value)).monospacedDigit().fixedSize().gridColumnAlignment(.trailing)
        }
    }

    @ViewBuilder
    private func goals(today: TimeInterval, week: TimeInterval, month: TimeInterval) -> some View {
        let target = MonthlyTarget(preferences: preferences, tracked: month, now: now, calendar: store.calendar)
        if preferences.dailyGoalHours > 0 || preferences.weeklyGoalHours > 0 || target.hours > 0 {
            VStack(alignment: .leading, spacing: 14) {
                Text(.goalsTitle).font(.headline).accessibilityAddTraits(.isHeader)
                if preferences.dailyGoalHours > 0 {
                    goal(.goalsDaily, value: today, hours: preferences.dailyGoalHours)
                }
                if preferences.weeklyGoalHours > 0 {
                    goal(.goalsWeekly, value: week, hours: preferences.weeklyGoalHours)
                }
                if target.hours > 0 {
                    goal(.goalsMonthly, value: month, hours: target.hours, weekdays: target.weekdaysLeft)
                    monthlyPace(target)
                }
            }
        }
    }

    @ViewBuilder
    private func monthlyPace(_ target: MonthlyTarget) -> some View {
        if target.remaining == 0 {
            Text(.goalsMonthlyReached).foregroundStyle(.secondary)
        } else if let pace = target.perWeekday {
            HStack {
                InfoLabel(title: .goalsPerWeekday, explanation: .goalsPaceHelp)
                Spacer()
                Text(TrackedTime.clock(pace, showsSeconds: false)).monospacedDigit().bold()
            }
        } else {
            Text(.goalsNoWeekdays).foregroundStyle(.secondary)
        }
    }

    private func goal(
        _ title: LocalizedStringResource, value: TimeInterval, hours: Double, weekdays: Int? = nil
    ) -> some View {
        let minutesLeft = ceil(max(0, hours * 3600 - value) / 60)
        return VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                Spacer()
                Text(TrackedTime.clock(value, showsSeconds: false) + " / " + TrackedTime.clock(
                    hours * 3600,
                    showsSeconds: false
                ))
                .monospacedDigit()
            }
            ProgressView(value: min(value, hours * 3600), total: hours * 3600)
            HStack {
                Text(.goalsRemaining).font(.caption).foregroundStyle(.secondary)
                Text(TrackedTime.clock(minutesLeft * 60, showsSeconds: false))
                    .font(.caption.monospacedDigit())
                if let weekdays, weekdays > 0, minutesLeft > 0 {
                    Spacer()
                    Text(.goalsWeekdaysLeft).font(.caption).foregroundStyle(.secondary)
                    Text(weekdays, format: .number).font(.caption.monospacedDigit())
                }
            }
        }
    }

    private func metric(_ title: LocalizedStringResource, _ seconds: TimeInterval) -> some View {
        MetricView(title: title, value: TrackedTime.clock(seconds))
    }

    private func analysis(_ component: Calendar.Component, at now: Date) -> TimeAnalysis {
        let interval = store.calendar.dateInterval(of: component, for: now) ?? DateInterval(start: now, duration: 0)
        return TimeAnalysis(entries: data.entries, calendar: store.calendar, interval: interval, now: now)
    }
}
