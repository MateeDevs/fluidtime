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

    let app: StoreOf<AppFeature>
    let lunchWindow: LunchWindow
    let canEdit: Bool
    var editor: StoreOf<EntryEditorFeature>?
    let edit: (TimeEntry) -> Void

    var body: some View {
        TimelineView(.everyMinute) { context in
            let date = (editor == nil ? nil : anchorDay) ?? displayedDate ?? context.date
            if let week = calendar.dateInterval(of: .weekOfYear, for: date) {
                let days = visibleDays(in: week)
                VStack(spacing: 0) {
                    navigation(week: week, days: days, today: context.date)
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

    private func visibleDays(in week: DateInterval) -> [Date] {
        let days = CalendarDayLayout.visibleDays(in: week, calendar: calendar,
                                                 weekdaysOnly: app.preferences.workspace.calendarWeekdaysOnly)
        // Keep the popover anchored if weekends are hidden while editing a weekend entry.
        if editor != nil, let anchorDay, !days.contains(anchorDay) {
            return CalendarDayLayout.visibleDays(in: week, calendar: calendar, weekdaysOnly: false)
        }
        return days
    }

    private func navigation(week: DateInterval, days: [Date], today: Date) -> some View {
        let first = days.first ?? week.start
        let last = days.last ?? first
        let currentYear = [first, last].allSatisfy { calendar.isDate($0, equalTo: today, toGranularity: .year) }
        let format = Date.IntervalFormatStyle(timeZone: calendar.timeZone).month(.abbreviated).day()
        return HStack {
            Text(first ..< last, format: currentYear ? format : format.year())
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
                let isToday = calendar.isDate(date, inSameDayAs: today)
                VStack(spacing: 2) {
                    Text(date, format: .dateTime.weekday(.abbreviated)).font(.caption)
                    Text(date, format: .dateTime.day()).font(.headline)
                        .frame(width: 26, height: 26)
                        .foregroundStyle(isToday ? Color(nsColor: .selectedMenuItemTextColor) : .primary)
                        .background(isToday ? Color.accentColor : .clear, in: .circle)
                }
                .foregroundStyle(isToday ? Color.accentColor : .secondary)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(date, format: .dateTime.weekday().month().day()))
            }
        }.padding(.bottom, 6)
    }

    private func hourLabels(_ hours: Int, reference: Date) -> some View {
        VStack(alignment: .trailing, spacing: 0) {
            ForEach(0 ..< hours, id: \.self) { hour in
                Text(reference.addingTimeInterval(Double(hour) * 3600), style: .time)
                    .font(.caption2).foregroundStyle(.secondary)
                    .frame(height: hourHeight, alignment: .topTrailing)
                    .id(hour)
            }
        }.frame(width: 64)
    }

    private func grid(days: [Date], week: DateInterval, now: Date) -> some View {
        let intervals = days.compactMap { calendar.dateInterval(of: .day, for: $0) }
        let reference = intervals.first { $0.duration == 86400 }?.start ?? week.start
        let data = app.data
        let entries = data.entries.filter { $0.start < week.end && ($0.end ?? now) > week.start }
        let analysis = TimeAnalysis(entries: entries, calendar: calendar, interval: week, now: now,
                                    lunchWindow: lunchWindow)
        let hours = Int(ceil((intervals.map(\.duration).max() ?? 86400) / 3600))
        return ScrollViewReader { reader in
            ScrollView {
                HStack(alignment: .top, spacing: 0) {
                    hourLabels(hours, reference: reference)
                    ForEach(intervals, id: \.start) { day in
                        CalendarDayColumn(
                            app: app, day: day, now: now, hourHeight: hourHeight,
                            lunch: analysis.days.first { $0.date == day.start }?.lunchInterval,
                            entries: entries.filter {
                                $0.start < day.end && ($0.end ?? now) >= day.start
                            }, projects: data.projects, selection: $selection, canEdit: canEdit,
                            anchorDay: $anchorDay
                        ) { entry in
                            anchorDay = day.start
                            edit(entry)
                        }
                        .overlay(alignment: .topLeading) {
                            if day.start <= now, now < day.end {
                                Rectangle().fill(.red).frame(height: 1)
                                    .overlay(alignment: .leading) { Circle().fill(.red).frame(width: 6, height: 6) }
                                    .offset(y: now.timeIntervalSince(day.start) / 3600 * hourHeight)
                                    .allowsHitTesting(false)
                                    .accessibilityHidden(true)
                            }
                        }
                    }
                }
            }
            .calendarFinishPopup()
            .simultaneousGesture(MagnifyGesture()
                .updating($magnification) { value, state, _ in state = value.magnification }
                .onEnded { zoom = boundedZoom(zoom * $0.magnification) })
            .onAppear {
                let first = analysis.days.filter { days.contains($0.date) }
                    .compactMap(\.firstStart).map { calendar.component(.hour, from: $0) }.min()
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
