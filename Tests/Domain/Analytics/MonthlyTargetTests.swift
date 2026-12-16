@testable import FluidtimeCore
import Foundation
import Testing

struct MonthlyTargetTests {
    @Test func `automatic target includes today and rounds the remaining share up to a minute`() throws {
        let target = try MonthlyTarget(preferences: WorkspacePreferences(), tracked: 145 * 3600 - 1,
                                       now: AnalyticsFixtures.date("2026-02-26T14:00:00Z"),
                                       calendar: AnalyticsFixtures.calendar())
        #expect(target.hours == 160)
        #expect(target.weekdaysLeft == 2)
        #expect(target.perWeekday == 451 * 60)
    }

    @Test func `automatic target uses four configured weeks even in a month with 23 weekdays`() throws {
        var preferences = WorkspacePreferences()
        let date = try AnalyticsFixtures.date("2026-12-16T08:00:00Z")
        let calendar = try AnalyticsFixtures.calendar("Europe/Prague")
        let target = MonthlyTarget(
            preferences: preferences,
            tracked: 84 * 3600 + 36 * 60,
            now: date,
            calendar: calendar
        )
        #expect(target.hours == 160)
        #expect(target.weekdaysLeft == 12)
        #expect(target.perWeekday == 377 * 60)
        preferences.weeklyGoalHours = 35
        #expect(MonthlyTarget(preferences: preferences, tracked: 0, now: date, calendar: calendar).hours == 140)
        preferences.weeklyGoalHours = 0
        preferences.dailyGoalHours = 7.5
        #expect(MonthlyTarget(preferences: preferences, tracked: 0, now: date, calendar: calendar).hours == 150)
    }

    @Test func `account weekend at month end has no weekday projection`() throws {
        var preferences = WorkspacePreferences()
        preferences.monthlyGoalHours = 150
        let target = try MonthlyTarget(preferences: preferences, tracked: 145 * 3600,
                                       now: AnalyticsFixtures.date("2026-02-27T23:30:00Z"),
                                       calendar: AnalyticsFixtures.calendar("Europe/Prague"))
        #expect(target.remaining == 5 * 3600)
        #expect(target.weekdaysLeft == 0)
        #expect(target.perWeekday == nil)
    }

    @Test func `fixed targets clamp completed work at zero and allow disabling`() throws {
        var preferences = WorkspacePreferences()
        for hours in [0.0, 150.5] {
            preferences.monthlyGoalHours = hours
            let target = try MonthlyTarget(preferences: preferences, tracked: 151 * 3600,
                                           now: AnalyticsFixtures.date("2026-02-25T10:00:00Z"),
                                           calendar: AnalyticsFixtures.calendar())
            #expect(target.hours == hours)
            #expect(target.remaining == 0)
            #expect(target.perWeekday == 0)
        }
    }
}
