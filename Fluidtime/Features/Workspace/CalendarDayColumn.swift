import ComposableArchitecture
import SwiftUI

struct CalendarDayColumn: View {
    @Environment(\.timeZone) private var timeZone
    @Environment(\.locale) private var locale
    let app: StoreOf<AppFeature>
    let day: DateInterval
    let now: Date
    let hourHeight: CGFloat
    let lunch: DateInterval?
    let entries: [TimeEntry]
    let projects: [Project]
    @Binding var selection: String?
    let canEdit: Bool
    @Binding var anchorDay: Date?
    @GestureState private var dragged: DateInterval?

    let edit: (TimeEntry) -> Void

    private var anchorsEditor: Bool { anchorDay == day.start }

    private func offset(_ date: Date) -> CGFloat {
        date.timeIntervalSince(day.start) / 3600 * hourHeight
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    hourLines
                    if let lunch {
                        lunchCard(lunch)
                            .offset(y: offset(lunch.start))
                    }
                    if day.start <= now, now < day.end {
                        finishMarker(width: geometry.size.width)
                    }
                }
                .frame(width: geometry.size.width, height: offset(day.end), alignment: .topLeading)
                .contentShape(Rectangle())
                .gesture(rangeDrag, including: canEdit ? .all : .subviews)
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
                            .contentShape(Rectangle())
                            .contextMenu {
                                EntryActionMenu(
                                    entry: block.entry,
                                    isPinned: app.pinnedPresets.contains {
                                        $0.description == (block.entry.description ?? "") &&
                                            $0.projectId == (block.entry.projectId ?? "")
                                    },
                                    hasActiveTimer: app.data.active != nil, canEdit: canEdit,
                                    disablesActions: !canEdit, perform: { app.send($0) },
                                    edit: {
                                        selection = block.id
                                        edit(block.entry)
                                    }
                                )
                            }
                            .anchorPreference(key: CalendarEditorAnchor.self, value: .bounds) { bounds in
                                anchorsEditor && selection == block.id ? bounds : nil
                            }
                            .offset(x: CGFloat(block.lane) * width + 1, y: offset(block.start))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                if let interval = dragged ?? proposedInterval {
                    CalendarRangeBlock(interval: interval, hourHeight: hourHeight)
                        .frame(width: geometry.size.width)
                        .anchorPreference(key: CalendarEditorAnchor.self, value: .bounds) { $0 }
                        .offset(y: offset(interval.start))
                        .allowsHitTesting(false)
                }
                Rectangle().fill(.separator).frame(width: 1).allowsHitTesting(false)
            }
        }.frame(height: offset(day.end))
    }

    @ViewBuilder
    private func finishMarker(width: CGFloat) -> some View {
        let data = app.data
        let estimate = WorkFinish.calculate(targetHours: app.preferences.workspace.dailyGoalHours,
                                            tracked: data.total(in: .day, at: now), now: now)
        if data.lastSynced != nil, let calendar = data.user?.calendar, let estimate {
            if case let .expected(finish) = estimate, finish < day.end {
                let message = estimate.message(data: data, now: now, calendar: calendar, locale: locale)
                CalendarFinishMarker(message: message)
                    .frame(width: width)
                    .onTapGesture { selection = nil }
                    .offset(y: offset(finish) - 7)
            }
        }
    }

    private var proposedInterval: DateInterval? {
        guard anchorsEditor, let editor = app.destination?.editor, editor.isNew, let end = editor.entry.end
        else { return nil }
        return DateInterval(start: editor.entry.start, end: end)
    }

    private func range(_ value: DragGesture.Value) -> DateInterval? {
        guard canEdit, abs(value.translation.height) >= 3 else { return nil }
        return CalendarDayLayout.selection(day: day, from: value.startLocation.y * 3600 / hourHeight,
                                           to: value.location.y * 3600 / hourHeight)
    }

    private var rangeDrag: some Gesture {
        DragGesture(minimumDistance: 3)
            .updating($dragged) { value, interval, _ in interval = range(value) }
            .onEnded { value in
                guard let interval = range(value) else { return }
                selection = nil
                anchorDay = day.start
                app.send(.view(.calendarRangeSelected(interval)))
            }
    }

    private func lunchCard(_ gap: DateInterval) -> some View {
        let duration = TrackedTime.clock(gap.duration, showsSeconds: gap.duration < 60)
        let style = Date.IntervalFormatStyle(timeZone: timeZone).month(.abbreviated).day().hour().minute()
        let range = (gap.start ..< gap.end).formatted(style)
        let height = offset(gap.end) - offset(gap.start)
        return RoundedRectangle(cornerRadius: 4)
            .fill(.orange.opacity(0.04))
            .overlay {
                if height >= 14 {
                    VStack(spacing: 2) {
                        HStack(spacing: 4) {
                            Image(systemName: "fork.knife").foregroundStyle(.orange)
                            Text(verbatim: duration).monospacedDigit()
                        }.font(.caption.weight(.medium))
                        if height >= 36 {
                            ViewThatFits(in: .horizontal) {
                                Text(.analyticsLunchTime).font(.caption2).foregroundStyle(.secondary).fixedSize()
                                Color.clear.frame(width: 0, height: 0)
                            }
                        }
                    }
                }
            }
            .frame(height: height)
            .padding(.horizontal, 2)
            .contentShape(Rectangle())
            .help(String(localized: .analyticsLunchTime) + "\n" + range)
            .onTapGesture { selection = nil }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(.analyticsLunchTime))
            .accessibilityValue(Text(verbatim: range + ", " + duration))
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

struct CalendarRangeBlock: View {
    @Environment(\.timeZone) private var timeZone
    let interval: DateInterval
    let hourHeight: CGFloat

    var body: some View {
        let style = Date.IntervalFormatStyle(timeZone: timeZone).hour().minute()
        RoundedRectangle(cornerRadius: 4)
            .fill(Color.accentColor.opacity(0.18))
            .overlay {
                RoundedRectangle(cornerRadius: 4).strokeBorder(Color.accentColor, lineWidth: 1)
            }
            .overlay(alignment: .topLeading) {
                Text(verbatim: (interval.start ..< interval.end).formatted(style))
                    .font(.caption.monospacedDigit()).lineLimit(1).padding(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(height: interval.duration / 3600 * hourHeight)
            .padding(.horizontal, 1)
    }
}
