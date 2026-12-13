import SwiftUI

struct TimeEntryField: View {
    let title: LocalizedStringResource
    @Binding var selection: Date
    var range: ClosedRange<Date> = .distantPast ... .distantFuture
    @Environment(\.calendar) private var calendar
    @FocusState private var focused: Bool
    @State private var draft: String?

    var body: some View {
        #if os(iOS)
            // Touch input uses the native time wheel instead of typed hours and minutes.
            DatePicker(
                String(localized: title), selection: $selection, in: range, displayedComponents: .hourAndMinute
            )
            .labelsHidden()
            .accessibilityLabel(title)
        #else
            typedField
        #endif
    }

    private var typedField: some View {
        TextField(String(localized: title), text: Binding(get: { draft ?? formatted }, set: update))
            .labelsHidden()
            .textFieldStyle(.roundedBorder)
            .monospacedDigit()
            .multilineTextAlignment(.center)
            .frame(width: 68)
            .focused($focused)
            .accessibilityLabel(title)
            .onChange(of: focused) { _, editing in
                if !editing {
                    draft = nil
                }
            }
            .onSubmit { draft = nil }
    }

    private var formatted: String {
        let hour = calendar.component(.hour, from: selection)
        let minute = calendar.component(.minute, from: selection)
        return String(format: "%02d:%02d", hour, minute)
    }

    private func update(_ text: String) {
        draft = text
        if let date = Self.date(from: text, on: selection, calendar: calendar, range: range), date != selection {
            selection = date
        }
    }

    static func date(
        from text: String, on selection: Date, calendar: Calendar, range: ClosedRange<Date>
    ) -> Date? {
        let parts = text.trimmingCharacters(in: .whitespacesAndNewlines).split(
            separator: ":",
            omittingEmptySubsequences: false
        )
        guard let first = parts.first else { return nil }
        let hourText: Substring
        let minuteText: Substring
        if parts.count == 2 {
            hourText = first
            minuteText = parts[1]
        } else if parts.count == 1, first.count == 4 {
            hourText = first.dropLast(2)
            minuteText = first.suffix(2)
        } else {
            return nil
        }
        guard (1 ... 2).contains(hourText.count), minuteText.count == 2,
              hourText.allSatisfy(\.isNumber), minuteText.allSatisfy(\.isNumber),
              let hour = Int(hourText), hour < 24, let minute = Int(minuteText), minute < 60 else { return nil }
        let current = calendar.dateComponents([.hour, .minute, .second], from: selection)
        let difference = (hour - (current.hour ?? 0)) * 3600 + (minute - (current.minute ?? 0)) * 60
        // Preserve the occurrence of a repeated hour when adjusting its minutes.
        let relative = selection.addingTimeInterval(Double(difference - (current.second ?? 0)))
        let date: Date
        if calendar.component(.hour, from: relative) == hour, calendar.component(.minute, from: relative) == minute {
            date = relative
        } else {
            guard let adjusted = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: selection,
                                               matchingPolicy: .strict) else { return nil }
            date = adjusted
        }
        guard calendar.isDate(date, inSameDayAs: selection) else { return nil }
        return range.contains(date) ? date : nil
    }
}
