import AppKit
import ComposableArchitecture
@testable import FluidtimeCore
import SwiftUI

extension ReviewPreviewFixtures {
    func overviewCases() -> [ReviewPreviewCase] {
        var cases = [
            preview("main-overview", .main),
            preview("main-invoice-locked", .main) { $0.workspace.tab = .invoice },
            preview("main-overview-charts", .main) { $0.workspace.tab = .analysis },
            preview("main-overview-daily", .main) { $0.workspace.tab = .daily },
            preview("daily-projects", .main) { state in
                state.workspace.tab = .daily
                state.workspace.analysisPeriod = .custom
                state.data.entries = state.data.entries.map { entry in
                    guard entry.id == "day-1-15" else { return entry }
                    return Self.entry(entry.id, start: entry.start, end: entry.end, project: "web")
                }
            },
            ReviewPreviewCase("main-welcome", .main, state: AppFeature.State()),
            preview("main-overview-empty", .main) { $0.data.active = nil; $0.data.entries = [] },
            preview("main-overview-unsynced", .main) { $0.data.lastSynced = nil },
            preview("main-overview-updating", .main) { $0.workID = UUID(0); $0.showsProgress = true },
            preview("main-overview-error", .main) {
                $0.error = "Couldn't refresh your entries. Check your connection and try again."
            },
            preview("main-overview-reminder", .main) { $0.reminder = .idle },
            preview("main-overview-custom", .main) { $0.workspace.analysisPeriod = .custom },
            preview("main-overview-monthly-reached", .main) { $0.preferences.workspace.monthlyGoalHours = 0.5 },
            preview("main-overview-targets-off", .main) {
                $0.preferences.workspace.dailyGoalHours = 0; $0.preferences.workspace.weeklyGoalHours = 0
            },
            preview("main-overview-idle", .main) { $0.data.active = nil; $0.data.entries.removeFirst() }
        ]
        var minimum = preview("main-overview-minimum", .main)
        minimum.size = NSSize(width: 820, height: 620)
        cases.append(minimum)
        var middle = preview("main-overview-middle", .main)
        middle.scroll = 0.5
        cases.append(middle)
        var bottom = preview("main-overview-bottom", .main)
        bottom.scroll = 1
        cases.append(bottom)
        var minimumBottom = preview("main-overview-minimum-bottom", .main)
        minimumBottom.size = minimum.size
        minimumBottom.scroll = 1
        cases.append(minimumBottom)
        var dark = preview("main-overview-dark", .main)
        dark.dark = true
        cases.append(dark)
        return cases + projectChartCases + narrowReportCases + hoverCases
    }

    private var projectChartCases: [ReviewPreviewCase] {
        [preview("project-bars-single", .projectBars)] + [WorkspaceFeature.Tab.overview, .analysis, nil].map { tab in
            let name = tab == .overview ? "overview-project-bars" : "analysis-project-bars"
            return preview(tab == nil ? "project-bars-hover" : name, tab == nil ? .projectBars : .main) { state in
                state.workspace.tab = tab
                state.data.entries = state.data.entries.map { entry in
                    guard entry.id.hasSuffix("-15") else { return entry }
                    return Self.entry(entry.id, start: entry.start, end: entry.end, project: "web")
                }
            }
        }
    }

    private var narrowReportCases: [ReviewPreviewCase] {
        var trends = preview("main-analysis-narrow", .main) { $0.workspace.tab = .analysis }
        trends.size = NSSize(width: 820, height: 620)
        trends.dark = true
        var dailyNarrow = preview("main-overview-daily-narrow", .main) {
            $0.workspace.tab = .daily
        }
        dailyNarrow.size = NSSize(width: 640, height: 760)
        return [trends, dailyNarrow]
    }

    private var hoverCases: [ReviewPreviewCase] {
        [
            preview("daily-hover-project", .timeline(0.03)),
            preview("daily-hover-lunch", .timeline(0.46)),
            preview("daily-hover-end", .timeline(0.98))
        ]
    }

    func historyCases() -> [ReviewPreviewCase] {
        var cases = [
            preview("main-history", .main),
            preview("main-history-custom", .main) { $0.workspace.history.period = .custom },
            preview("main-history-no-results", .main) { $0.workspace.history.search = "no matching task" },
            preview("main-history-empty", .main) { $0.data.active = nil; $0.data.entries = [] },
            preview("main-history-updating", .main) { $0.workID = UUID(0); $0.showsProgress = true },
            preview("main-history-export-error", .main) { $0.workspace.exportError = String(localized: .exportFailed) }
        ].map { item in var item = item; item.state.workspace.tab = .history; return item }
        let previous = calendar.date(byAdding: .year, value: -1, to: now)!
        let acrossYears = preview("main-history-years", .main) {
            $0.workspace.tab = .history
            $0.workspace.history.period = .custom
            $0.workspace.history.start = previous
            $0.data.entries = [$0.data.active, Self.entry("previous", start: previous,
                                                          end: previous.addingTimeInterval(3600))].compactMap(\.self)
        }
        cases.append(acrossYears)
        var darkYears = ReviewPreviewCase("main-history-years-dark", .main, state: acrossYears.state)
        darkYears.dark = true
        cases.append(darkYears)
        var bottom = preview("main-history-bottom", .main) { $0.workspace.tab = .history }
        bottom.scroll = 1
        cases.append(bottom)
        var minimum = preview("main-history-minimum", .main) { $0.workspace.tab = .history }
        minimum.size = NSSize(width: 820, height: 620)
        var customMinimum = preview("main-history-custom-minimum", .main) {
            $0.workspace.tab = .history; $0.workspace.history.period = .custom
        }
        customMinimum.size = minimum.size
        var dark = preview("main-history-dark", .main) { $0.workspace.tab = .history }
        dark.dark = true
        return cases + [minimum, customMinimum, dark] + calendarCases()
    }

    private func calendarCases() -> [ReviewPreviewCase] {
        var lunch = preview("calendar-lunch", .main) { $0.workspace.tab = .calendar }
        lunch.scroll = 0.55
        var narrow = preview("calendar-lunch-dark", .main) { $0.workspace.tab = .calendar }
        narrow.scroll = 0.55
        narrow.dark = true
        narrow.size = NSSize(width: 820, height: 620)
        var weekdays = preview("calendar-weekdays", .main) {
            $0.workspace.tab = .calendar
            $0.preferences.workspace.calendarWeekdaysOnly = true
        }
        weekdays.scroll = lunch.scroll
        var finish = preview("calendar-finish-dark", .main) {
            $0.workspace.tab = .calendar
            $0.preferences.workspace.dailyGoalHours = 3
        }
        finish.dark = true
        finish.size = narrow.size
        finish.scroll = narrow.scroll
        var noTarget = preview("calendar-no-target", .main) {
            $0.workspace.tab = .calendar
            $0.preferences.workspace.dailyGoalHours = 0
        }
        noTarget.scroll = lunch.scroll
        let hover = preview("calendar-finish-hover", .finishHover)
        return [lunch, narrow, weekdays, finish, noTarget, hover]
    }

    func earningsCases() -> [ReviewPreviewCase] {
        let cases = [
            preview("main-earnings-locked", .main),
            preview("main-earnings-verifying", .main) {
                $0.earnings.pendingSurface = .preview; $0.earnings.operation = UUID(0); $0.earnings.showsProgress = true
            },
            preview("main-earnings-auth-error", .main) { $0.earnings.error = String(localized: .earningsTouchIdFailed)
            },
            preview("main-earnings-unavailable", .main) {
                $0.earnings.error = String(localized: .earningsTouchIdUnavailable)
            },
            preview("main-earnings-unlocked", .main) { unlocked(&$0, surface: .preview) },
            preview("main-earnings-zero-rate", .main) {
                unlocked(&$0, surface: .preview); $0.earnings.settings?.hourlyRate = 0
            },
            preview("main-earnings-billable-only", .main) {
                unlocked(&$0, surface: .preview); $0.workspace.billableOnly = true
            },
            preview("main-earnings-custom", .main) {
                unlocked(&$0, surface: .preview); $0.workspace.analysisPeriod = .custom
            },
            preview("main-earnings-unsynced", .main) { unlocked(&$0, surface: .preview); $0.data.lastSynced = nil }
        ]
        .map { item in
            var item = item; item.state.workspace.tab = .overview; item.state.preferences.workspace
                .earningsEnabled = true; return item
        }
        var minimum = preview("main-earnings-minimum", .main) {
            $0.workspace.tab = .overview; unlocked(&$0, surface: .preview)
        }
        minimum.size = NSSize(width: 820, height: 620)
        var dark = preview("main-earnings-dark", .main) {
            $0.workspace.tab = .overview; unlocked(&$0, surface: .preview)
        }
        dark.dark = true
        return cases + [minimum, dark]
    }
}

@MainActor
extension ReviewPreviewCase {
    var finishHoverPreview: AnyView {
        AnyView(CalendarFinishMarker(message: .finishExpectedAt("16:45"), hovered: true)
            .frame(width: 84)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
            .calendarFinishPopup())
    }

    var projectBarsPreview: AnyView {
        let analysis = state.workspace.analysis(state.data, at: .now, lunchWindow: LunchWindow())
        let hovered = analysis.days.last { $0.projectTotals.count > 1 } ?? analysis.days.last
        return AnyView(DailyWorkChart(days: analysis.days, calendar: analysis.calendar, projects: state.data.projects,
                                      hoveredDate: hovered?.date).padding())
    }

    func timelinePreview(_ fraction: CGFloat) -> AnyView {
        let calendar = state.workspace.calendar
        let end = calendar.startOfDay(for: .now)
        let start = calendar.date(byAdding: .day, value: -1, to: end)!
        let analysis = TimeAnalysis(entries: state.data.entries, calendar: calendar,
                                    interval: DateInterval(start: start, end: end), now: end)
        let projects = Dictionary(uniqueKeysWithValues: state.data.projects.map { ($0.id, $0) })
        return AnyView(DailyWorkTimeline(day: analysis.days[0], projects: projects, hoverFraction: fraction)
            .padding(.horizontal, 16).padding(.top, 48))
    }
}
