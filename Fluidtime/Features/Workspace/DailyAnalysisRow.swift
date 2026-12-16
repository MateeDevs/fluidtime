import SwiftUI

struct DailyAnalysisRow: View {
    let day: WorkDay
    let projects: [String: Project]
    let showsYear: Bool

    var body: some View {
        let date = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text(day.date, format: showsYear ? date.year() : date)
                    .font(.headline).accessibilityAddTraits(.isHeader)
                Spacer()
                Text(.analyticsWorkTime).foregroundStyle(.secondary)
                Text(TrackedTime.clock(day.work, showsSeconds: false))
                    .font(.title3.monospacedDigit()).fontWeight(.semibold)
            }
            if day.firstStart != nil {
                VStack(spacing: 8) {
                    DailyWorkTimeline(day: day, projects: projects)
                    HStack {
                        boundary(.analyticsFirstStart, day.firstStart)
                        Spacer()
                        boundary(.analyticsLastEnd, day.lastEnd, alignment: .trailing)
                    }
                }
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 16) { metrics }
                        .frame(minWidth: 360)
                    VStack(alignment: .leading, spacing: 12) { metrics }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var metrics: some View {
        metric(.analyticsTimeAtWork, day.timeAtWork)
        metric(.analyticsLunchTime, day.lunch)
        metric(.analyticsUntrackedGaps, day.gaps)
    }

    private func metric(_ title: LocalizedStringResource, _ duration: TimeInterval) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).foregroundStyle(.secondary).font(.caption)
            Text(TrackedTime.clock(duration, showsSeconds: false))
                .font(.callout.monospacedDigit()).fontWeight(.medium)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func boundary(
        _ title: LocalizedStringResource, _ date: Date?, alignment: HorizontalAlignment = .leading
    ) -> some View {
        VStack(alignment: alignment, spacing: 3) {
            Text(title).foregroundStyle(.secondary)
            if let date {
                Text(date, style: .time).monospacedDigit()
            } else {
                Text(.durationUnavailable)
            }
        }
        .font(.caption)
        .accessibilityElement(children: .combine)
    }
}
