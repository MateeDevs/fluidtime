@testable import FluidtimeCore
import Foundation
import Testing

struct CalendarDayLayoutTests {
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
