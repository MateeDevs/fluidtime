import SwiftUI

struct CalendarDayColumn: View {
    let day: DateInterval
    let hourHeight: CGFloat
    let entries: [TimeEntry]
    let projects: [Project]
    @Binding var selection: String?
    let canEdit: Bool
    let anchorsEditor: Bool
    let edit: (TimeEntry) -> Void

    private func offset(_ date: Date) -> CGFloat {
        date.timeIntervalSince(day.start) / 3600 * hourHeight
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                hourLines
                TimelineView(.periodic(from: .now, by: entries.contains { $0.end == nil } ? 1 : 86400)) { context in
                    ZStack(alignment: .topLeading) {
                        Color.clear.allowsHitTesting(false)
                        ForEach(CalendarDayLayout.blocks(entries: entries, day: day, now: context.date)) { block in
                            let width = geometry.size.width / CGFloat(block.laneCount)
                            CalendarEntryBlock(
                                entry: block.entry,
                                project: projects.first { $0.id == block.entry.projectId },
                                selected: selection == block.id,
                                now: context.date,
                                select: { selection = block.id },
                                open: {
                                    if canEdit {
                                        edit(block.entry)
                                    }
                                }
                            )
                            .frame(width: max(1, width - 2),
                                   height: max(1, offset(block.end) - offset(block.start)))
                            .anchorPreference(key: CalendarEditorAnchor.self, value: .bounds) { bounds in
                                anchorsEditor && selection == block.id ? bounds : nil
                            }
                            .offset(x: CGFloat(block.lane) * width + 1, y: offset(block.start))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                Rectangle().fill(.separator).frame(width: 1).allowsHitTesting(false)
            }
        }.frame(height: offset(day.end))
    }

    private var hourLines: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(0 ..< Int(ceil(day.duration / 3600)), id: \.self) { hour in
                VStack(alignment: .leading, spacing: 0) {
                    Divider()
                    if day.duration != 86400 {
                        Text(day.start.addingTimeInterval(Double(hour) * 3600), style: .time)
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                }.frame(height: hourHeight, alignment: .topLeading)
            }
        }
        .contentShape(Rectangle()).onTapGesture { selection = nil }
        .accessibilityHidden(true)
    }
}
