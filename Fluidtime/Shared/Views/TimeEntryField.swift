import SwiftUI

struct TimeEntryField: View {
    let title: LocalizedStringResource
    @Binding var selection: Date
    var range: ClosedRange<Date> = .distantPast ... .distantFuture
    var commitOnExit = false
    @Environment(\.calendar) private var calendar
    @FocusState private var focused: Bool
    @State private var draft: String?

    var body: some View {
        let text = Binding(get: { draft ?? formatted }, set: update)
        let status = inputStatus
        HStack(spacing: 4) {
            Group {
                if #available(macOS 15, *) {
                    SelectableTimeText(title: title, text: text, focused: focused)
                } else {
                    TextField(String(localized: title), text: text)
                }
            }
            .labelsHidden()
            .textFieldStyle(.roundedBorder)
            .monospacedDigit()
            .multilineTextAlignment(.center)
            .frame(width: 68)
            .focused($focused)
            .accessibilityLabel(title)
            .accessibilityHint(status == .invalid ? .editorTimeInvalid : .editorTimeHelp)
            .overlay {
                if status == .invalid {
                    RoundedRectangle(cornerRadius: 6).strokeBorder(.red)
                        .allowsHitTesting(false)
                }
            }
            .onChange(of: focused) { _, editing in
                if !editing { finish() }
            }
            .onSubmit {
                finish()
                focused = false
            }
            .onKeyPress(keys: [.upArrow, .downArrow]) { press in
                let minutes = press.modifiers.contains(.shift) ? 5 : 1
                step(press.key == .upArrow ? minutes : -minutes)
                return .handled
            }
            .onKeyPress(.escape) {
                guard draft != nil else { return .ignored }
                draft = nil
                return .handled
            }
            Stepper {
                Text(title)
            } onIncrement: {
                step(1)
            } onDecrement: {
                step(-1)
            }
            .labelsHidden()
            .accessibilityValue(formatted)
        }
        .fixedSize()
        .help(status == .invalid ? .editorTimeInvalid : .editorTimeHelp)
        .preference(key: TimeInputStatus.self, value: status)
    }

    private var inputStatus: TimeInputStatus {
        guard let draft, parse(draft) == nil else { return .valid }
        let completeLength = draft.contains(":") ? 5 : 4
        return focused && draft.count < completeLength ? .incomplete : .invalid
    }

    private func finish() {
        guard let draft, let date = parse(draft) else { return }
        if date != selection { selection = date }
        self.draft = nil
    }

    private func parse(_ text: String) -> Date? {
        Self.date(from: text, on: selection, calendar: calendar, range: range)
    }

    private func step(_ minutes: Int) {
        let base = draft.flatMap(parse) ?? selection
        guard let minute = calendar.dateInterval(of: .minute, for: base)?.start,
              let next = calendar.date(byAdding: .minute, value: minutes, to: minute),
              calendar.isDate(next, inSameDayAs: selection), range.contains(next) else { return }
        draft = nil
        selection = next
    }

    private var formatted: String {
        let hour = calendar.component(.hour, from: selection)
        let minute = calendar.component(.minute, from: selection)
        return String(format: "%02d:%02d", hour, minute)
    }

    private func update(_ text: String) {
        draft = text
        if !commitOnExit, let date = parse(text), date != selection {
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
        } else if parts.count == 1, (3 ... 4).contains(first.count) {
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

enum TimeInputStatus: Int, PreferenceKey {
    case valid, incomplete, invalid

    static let defaultValue = Self.valid

    static func reduce(value: inout Self, nextValue: () -> Self) {
        let next = nextValue()
        if next.rawValue > value.rawValue { value = next }
    }
}

@available(macOS 15, *)
private struct SelectableTimeText: View {
    let title: LocalizedStringResource
    @Binding var text: String
    @State private var selection: TextSelection?
    let focused: Bool

    var body: some View {
        TextField(title, text: $text, selection: $selection)
            .onChange(of: focused) { _, active in
                if active {
                    selection = TextSelection(range: text.startIndex ..< text.endIndex)
                }
            }
    }
}
