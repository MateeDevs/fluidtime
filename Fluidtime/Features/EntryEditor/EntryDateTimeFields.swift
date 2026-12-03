import SwiftUI

struct EntryDateTimeFields: View {
    let title: LocalizedStringResource
    @Binding var timestamp: Date
    var timeFirst = false
    @Environment(\.calendar) private var calendar
    @State private var showsCalendar = false

    var body: some View {
        LabeledContent {
            HStack(spacing: 8) {
                if timeFirst {
                    timeField
                }
                calendarButton
                if !timeFirst {
                    timeField
                }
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
                       in: ...Date.now, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding(12)
        }
    }

    private var timeField: some View {
        DatePicker(.editorTimeFor(String(localized: title)), selection: $timestamp,
                   displayedComponents: .hourAndMinute)
            .labelsHidden()
            .datePickerStyle(.stepperField)
            .controlSize(.large)
            .fixedSize()
            .scaleEffect(1.22)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
    }

    private var day: Binding<Date> {
        Binding(get: { calendar.startOfDay(for: timestamp) }, set: { date in
            let clock = calendar.dateComponents([.hour, .minute, .second], from: timestamp)
            guard let adjusted = calendar.date(bySettingHour: clock.hour ?? 0, minute: clock.minute ?? 0,
                                               second: clock.second ?? 0, of: date),
                calendar.isDate(adjusted, inSameDayAs: date) else { return }
            timestamp = adjusted
            showsCalendar = false
        })
    }
}
