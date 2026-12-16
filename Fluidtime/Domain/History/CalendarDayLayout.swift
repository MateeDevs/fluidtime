import Foundation

enum CalendarDayLayout {
    struct Block: Identifiable {
        let entry: TimeEntry
        let start: Date
        let end: Date
        var lane = 0
        var laneCount = 1

        var id: String {
            entry.id
        }
    }

    static func visibleDays(in week: DateInterval, calendar: Calendar, weekdaysOnly: Bool) -> [Date] {
        let days = (0 ..< 7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.start) }
        return weekdaysOnly ? days.filter { (2 ... 6).contains(calendar.component(.weekday, from: $0)) } : days
    }

    static func selection(day: DateInterval, from origin: TimeInterval, to endpoint: TimeInterval) -> DateInterval? {
        let step: TimeInterval = 5 * 60
        let lower = max(0, (min(origin, endpoint) / step).rounded() * step)
        let upper = min(day.duration, (max(origin, endpoint) / step).rounded() * step)
        guard upper > lower else { return nil }
        return DateInterval(start: day.start.addingTimeInterval(lower), duration: upper - lower)
    }

    static func blocks(entries: [TimeEntry], day: DateInterval, now: Date) -> [Block] {
        var blocks = entries.compactMap { entry -> Block? in
            let start = max(day.start, entry.start)
            let end = min(day.end, entry.end ?? now)
            guard start < end else { return nil }
            return Block(entry: entry, start: start, end: end)
        }.sorted { ($0.start, $0.id) < ($1.start, $1.id) }

        var laneEnds: [Date] = []
        var groupStart = 0
        for index in blocks.indices {
            let start = blocks[index].start
            if laneEnds.allSatisfy({ $0 <= start }) {
                for member in groupStart ..< index {
                    blocks[member].laneCount = laneEnds.count
                }
                groupStart = index
                laneEnds.removeAll(keepingCapacity: true)
            }
            if let lane = laneEnds.firstIndex(where: { $0 <= start }) {
                blocks[index].lane = lane
                laneEnds[lane] = blocks[index].end
            } else {
                blocks[index].lane = laneEnds.count
                laneEnds.append(blocks[index].end)
            }
        }
        for member in groupStart ..< blocks.count {
            blocks[member].laneCount = laneEnds.count
        }
        return blocks
    }
}
