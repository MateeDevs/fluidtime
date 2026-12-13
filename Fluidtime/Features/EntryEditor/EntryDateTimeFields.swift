import SwiftUI

struct EntryDateTimeFields: View {
    let title: LocalizedStringResource
    @Binding var timestamp: Date
    var range: ClosedRange<Date>?
    @Environment(\.calendar) private var calendar
    @State private var showsCalendar = false

    var body: some View {
        #if os(iOS)
            // The compact native picker presents date and time controls sized for touch.
            DatePicker(selection: $timestamp, in: range ?? .distantPast ... .now) { Text(title) }
        #else
            typedFields
        #endif
    }

    private var typedFields: some View {
        LabeledContent {
            HStack(spacing: 8) {
                TimeEntryField(title: .editorTimeFor(String(localized: title)), selection: $timestamp,
                               range: range ?? .distantPast ... .distantFuture)
                calendarButton
            }
        } label: { Text(title) }
    }

    private var calendarButton: some View {
        Button { showsCalendar.toggle() } label: {
            Label {
                Text(timestamp, format: .dateTime.year().month(.abbreviated).day())
            } icon: { Image(systemName: "calendar") }
        }
        .accessibilityLabel(.editorDateFor(String(localized: title)))
        .accessibilityValue(Text(timestamp, format: .dateTime.year().month().day()))
        .popover(isPresented: $showsCalendar) {
            DatePicker(.editorDateFor(String(localized: title)), selection: day,
                       in: dayRange, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding(12)
        }
    }

    private var dayRange: ClosedRange<Date> {
        guard let range else { return .distantPast ... .now }
        return calendar.startOfDay(for: range.lowerBound) ... calendar.startOfDay(for: range.upperBound)
    }

    private var day: Binding<Date> {
        Binding(get: { calendar.startOfDay(for: timestamp) }, set: { date in
            let clock = calendar.dateComponents([.hour, .minute, .second], from: timestamp)
            guard let adjusted = calendar.date(bySettingHour: clock.hour ?? 0, minute: clock.minute ?? 0,
                                               second: clock.second ?? 0, of: date),
                calendar.isDate(adjusted, inSameDayAs: date) else { return }
            timestamp = range.map { min(max(adjusted, $0.lowerBound), $0.upperBound) } ?? adjusted
            showsCalendar = false
        })
    }
}
