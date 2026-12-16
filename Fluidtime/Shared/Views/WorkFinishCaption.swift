import SwiftUI

struct WorkFinishCaption: View {
    let data: SessionData
    let targetHours: Double
    let tracked: TimeInterval
    let now: Date
    @Environment(\.locale) private var locale

    var body: some View {
        let finish = WorkFinish.calculate(targetHours: targetHours, tracked: tracked, now: now)
        if data.lastSynced != nil, let calendar = data.user?.calendar, let finish {
            Text(finish.message(data: data, now: now, calendar: calendar, locale: locale))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .help(.finishHelp)
        }
    }
}

extension WorkFinish {
    func message(data: SessionData, now: Date, calendar: Calendar, locale: Locale) -> LocalizedStringResource {
        guard case let .expected(date) = self else { return .finishTargetReached }
        let time = date.formatted(Date.FormatStyle(
            date: .omitted, time: .shortened, locale: locale,
            calendar: calendar, timeZone: calendar.timeZone
        ))
        let running = data.active != nil && !data.activeInAnotherOrganization
        if calendar.isDate(date, inSameDayAs: now) {
            return running ? .finishExpectedAt(time) : .finishStartNowAt(time)
        }
        return running ? .finishExpectedTomorrowAt(time) : .finishStartNowTomorrowAt(time)
    }
}
