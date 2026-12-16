@testable import FluidtimeCore
import Foundation
import Testing

struct CalendarDayLayoutTests {
    @Test(arguments: [1, 2, 7])
    func `five days hide weekends without changing the configured week`(_ start: Int) throws {
        var calendar = try AnalyticsFixtures.calendar("Europe/Prague")
        calendar.firstWeekday = start
        let date = try AnalyticsFixtures.date("2026-10-25T02:30:00Z")
        let week = try #require(calendar.dateInterval(of: .weekOfYear, for: date))
        let all = CalendarDayLayout.visibleDays(in: week, calendar: calendar, weekdaysOnly: false)
        let workdays = CalendarDayLayout.visibleDays(in: week, calendar: calendar, weekdaysOnly: true)
        #expect(all.count == 7)
        #expect(all.first == week.start)
        #expect(workdays.map { calendar.component(.weekday, from: $0) } == [2, 3, 4, 5, 6])
        #expect(all.allSatisfy { calendar.startOfDay(for: $0) == $0 })
    }

    @Test func `dragging snaps in either direction and stays within the calendar day`() {
        let day = DateInterval(start: Date(timeIntervalSince1970: 0), duration: 23 * 3600)
        let expected = DateInterval(start: day.start.addingTimeInterval(3600), duration: 900)
        #expect(CalendarDayLayout.selection(day: day, from: 3602, to: 4499) == expected)
        #expect(CalendarDayLayout.selection(day: day, from: 4499, to: 3602) == expected)
        #expect(CalendarDayLayout.selection(day: day, from: 3601, to: 3602) == nil)
        #expect(CalendarDayLayout.selection(day: day, from: -300, to: 86400) == day)
    }

    @Test func `overnight and running entries keep their identity on a clock change day`() throws {
        let calendar = try AnalyticsFixtures.calendar("Europe/Prague")
        let now = try AnalyticsFixtures.date("2026-10-25T02:30:00Z")
        let day = try #require(calendar.dateInterval(of: .day, for: now))
        let overnight = try AnalyticsFixtures.entry("a", start: "2026-10-24T21:00:00Z", end: "2026-10-25T01:30:00Z")
        let running = try AnalyticsFixtures.entry("b", start: "2026-10-25T00:30:00Z", end: nil)
        let next = try AnalyticsFixtures.entry("c", start: "2026-10-25T02:30:00Z", end: "2026-10-25T03:00:00Z")
        let blocks = CalendarDayLayout.blocks(entries: [running, next, overnight], day: day, now: now)
        #expect(blocks.map(\.id) == ["a", "b", "c"])
        #expect(blocks.map(\.laneCount) == [2, 2, 1])
        #expect(blocks.map(\.lane) == [0, 1, 0])
        #expect(blocks.first?.start == day.start)
        #expect(blocks[1].end == now)
        let previous = try #require(calendar.dateInterval(of: .day, for: overnight.start))
        let previousBlock = try #require(CalendarDayLayout.blocks(entries: [overnight], day: previous, now: now).first)
        #expect(previousBlock.id == blocks[0].id)
        #expect(previousBlock.end == blocks[0].start)
    }
}
