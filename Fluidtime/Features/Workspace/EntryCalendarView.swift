import ComposableArchitecture
import SwiftUI

struct EntryCalendarView: View {
    @Environment(\.calendar) private var calendar
    @State private var displayedDate: Date?
    @State private var selection: String?
    @State private var anchorDay: Date?
    @State private var zoom: CGFloat = 1
    @GestureState private var magnification: CGFloat = 1
    private let zoomRange: ClosedRange<CGFloat> = 0.5 ... 3

    private var hourHeight: CGFloat {
        56 * boundedZoom(zoom * magnification)
    }

    let data: SessionData
    let canEdit: Bool
    var editor: StoreOf<EntryEditorFeature>?
    let edit: (TimeEntry) -> Void

    var body: some View {
        TimelineView(.everyMinute) { context in
            let date = (editor == nil ? nil : anchorDay) ?? displayedDate ?? context.date
            if let week = calendar.dateInterval(of: .weekOfYear, for: date) {
                let days = (0 ..< 7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.start) }
                VStack(spacing: 0) {
                    navigation(week: week, lastDay: days.last ?? week.start)
                    dayHeaders(days, today: context.date)
                    Divider()
                    grid(days: days, week: week, now: context.date)
                }
            }
        }
        .overlayPreferenceValue(CalendarEditorAnchor.self) { anchor in
            GeometryReader { geometry in
                Color.clear
                    .allowsHitTesting(false)
                    .popover(isPresented: Binding(get: { editor != nil && anchor != nil }, set: { presented in
                        if !presented, let editor, !editor.isSaving {
                            editor.send(.view(.cancelTapped))
                        }
                    }), attachmentAnchor: .rect(.rect(anchor.map { geometry[$0] } ?? .zero)), arrowEdge: .trailing) {
                        if let editor {
                            EntryEditorView(store: editor)
                                .frame(width: 380)
                                .interactiveDismissDisabled(editor.isSaving)
                        }
                    }
            }
        }
    }

    private func navigation(week: DateInterval, lastDay: Date) -> some View {
        HStack {
            Text(week.start ..< lastDay, format: .interval.month(.abbreviated).day().year())
                .font(.headline)
            Spacer()
            ControlGroup {
                Button { zoom = boundedZoom(zoom / 1.25) } label: {
                    Label(.calendarZoomOut, systemImage: "minus.magnifyingglass").labelStyle(.iconOnly)
                }.disabled(zoom == zoomRange.lowerBound)
                Button { zoom = boundedZoom(zoom * 1.25) } label: {
                    Label(.calendarZoomIn, systemImage: "plus.magnifyingglass").labelStyle(.iconOnly)
                }.disabled(zoom == zoomRange.upperBound)
            }.fixedSize()
            ControlGroup {
                Button { move(from: week.start, weeks: -1) } label: {
                    Label(.calendarPreviousWeek, systemImage: "chevron.left").labelStyle(.iconOnly)
                }
                Button(.today) { displayedDate = nil; selection = nil }
                Button { move(from: week.start, weeks: 1) } label: {
                    Label(.calendarNextWeek, systemImage: "chevron.right").labelStyle(.iconOnly)
                }
            }.fixedSize()
        }.padding(12)
    }

    private func boundedZoom(_ value: CGFloat) -> CGFloat {
        min(max(value, zoomRange.lowerBound), zoomRange.upperBound)
    }

    private func move(from date: Date, weeks: Int) {
        displayedDate = calendar.date(byAdding: .weekOfYear, value: weeks, to: date)
        selection = nil
    }

    private func dayHeaders(_ days: [Date], today: Date) -> some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: 64, height: 0)
            ForEach(days, id: \.self) { date in
                VStack(spacing: 2) {
                    Text(date, format: .dateTime.weekday(.abbreviated)).font(.caption)
                    Text(date, format: .dateTime.day()).font(.headline)
                }
                .foregroundStyle(calendar.isDate(date, inSameDayAs: today) ? Color.accentColor : .primary)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(date, format: .dateTime.weekday().month().day()))
            }
        }.padding(.bottom, 6)
    }

    private func grid(days: [Date], week: DateInterval, now: Date) -> some View {
        let intervals = days.compactMap { calendar.dateInterval(of: .day, for: $0) }
        let reference = intervals.first { $0.duration == 86400 }?.start ?? week.start
        let entries = data.entries.filter { $0.start < week.end && ($0.end ?? now) > week.start }
        let hours = Int(ceil((intervals.map(\.duration).max() ?? 86400) / 3600))
        return ScrollViewReader { reader in
            ScrollView {
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .trailing, spacing: 0) {
                        ForEach(0 ..< hours, id: \.self) { hour in
                            Text(reference.addingTimeInterval(Double(hour) * 3600), style: .time)
                                .font(.caption2).foregroundStyle(.secondary)
                                .frame(height: hourHeight, alignment: .topTrailing)
                                .id(hour)
                        }
                    }.frame(width: 64)
                    ForEach(intervals, id: \.start) { day in
                        CalendarDayColumn(day: day, hourHeight: hourHeight, entries: entries.filter {
                            $0.start < day.end && ($0.end ?? now) >= day.start
                        }, projects: data.projects, selection: $selection, canEdit: canEdit,
                        anchorsEditor: anchorDay == day.start) { entry in
                            anchorDay = day.start
                            edit(entry)
                        }
                    }
                }
            }
            .simultaneousGesture(MagnifyGesture()
                .updating($magnification) { value, state, _ in state = value.magnification }
                .onEnded { zoom = boundedZoom(zoom * $0.magnification) })
            .onAppear {
                let first = entries.map { calendar.component(.hour, from: max(week.start, $0.start)) }.min()
                reader.scrollTo(min(first ?? 8, 8), anchor: .top)
            }
        }
    }
}

struct CalendarEditorAnchor: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        if let next = nextValue() {
            value = next
        }
    }
}
