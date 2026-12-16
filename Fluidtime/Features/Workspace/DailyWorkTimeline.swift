import SwiftUI

struct DailyWorkTimeline: View {
    let day: WorkDay
    let projects: [String: Project]
    @State var hoverFraction: CGFloat?
    @Environment(\.timeZone) private var timeZone

    private struct Segment {
        let interval: DateInterval
        let color: Color
        let title: Text
    }

    private var segments: [Segment] {
        var result = day.projectIntervals.flatMap { id, intervals in
            let project = projects[id]
            let title = project.map { Text(verbatim: $0.name) } ?? Text(id.isEmpty ? .noProject : .unavailableProject)
            return intervals.map { Segment(interval: $0, color: Color(projectHex: project?.color), title: title) }
        }
        if let lunch = day.lunchInterval {
            result.append(Segment(interval: lunch, color: .orange.opacity(0.55), title: Text(.analyticsLunchTime)))
        }
        return result
    }

    var body: some View {
        GeometryReader { geometry in
            if let start = day.firstStart, day.timeAtWork > 0 {
                let width = geometry.size.width
                let scale = width / day.timeAtWork
                let items = segments
                ZStack(alignment: .leading) {
                    Color.clear
                    ForEach(items, id: \.interval.start) { item in
                        item.color
                            .frame(width: item.interval.duration * scale)
                            .accessibilityLabel(item.title)
                            .offset(x: item.interval.start.timeIntervalSince(start) * scale)
                    }
                }
                .background(.quaternary)
                .clipShape(Capsule())
                .overlay {
                    Color.clear
                        .contentShape(Rectangle())
                        .onContinuousHover { phase in
                            switch phase {
                            case let .active(point): hoverFraction = point.x / max(1, width)
                            case .ended: hoverFraction = nil
                            }
                        }
                        .padding(.vertical, -5)
                }
                .overlay(alignment: .bottomLeading) {
                    if let hoverFraction {
                        let time = start.addingTimeInterval(hoverFraction * day.timeAtWork)
                        if let item = items.first(where: { $0.interval.start <= time && time < $0.interval.end }) {
                            tooltip(item, pointerX: hoverFraction * width, width: width)
                        }
                    }
                }
            }
        }
        .frame(height: 12)
    }

    private func tooltip(_ item: Segment, pointerX: CGFloat, width: CGFloat) -> some View {
        let format = Date.IntervalFormatStyle(timeZone: timeZone).hour().minute()
        let range = (item.interval.start ..< item.interval.end).formatted(format)
        let cardWidth = min(210, width)
        return VStack(alignment: .leading, spacing: 3) {
            item.title.font(.callout.weight(.medium)).lineLimit(1)
            Text(verbatim: range).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .frame(width: cardWidth, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .background(.regularMaterial, in: .rect(cornerRadius: 7))
        .overlay { RoundedRectangle(cornerRadius: 7).strokeBorder(.separator, lineWidth: 0.5) }
        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
        .offset(x: max(0, min(pointerX - cardWidth / 2, width - cardWidth)), y: -18)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
