import SwiftUI

struct CalendarEntryBlock: View {
    @Environment(\.timeZone) private var timeZone
    @FocusState private var focused: Bool
    let entry: TimeEntry
    let project: Project?
    let selected: Bool
    let now: Date
    let select: () -> Void
    let open: () -> Void

    var body: some View {
        let tint = Color(projectHex: project?.color)
        let style = Date.IntervalFormatStyle(timeZone: timeZone).month(.abbreviated).day().hour().minute()
        let range = (entry.start ..< max(entry.start, entry.end ?? now)).formatted(style)
        let details = [entry.description ?? entry.title, project?.name, range,
                       entry.end == nil ? String(localized: .historyRunning) : nil].compactMap(\.self)
            .joined(separator: "\n")
        GeometryReader { geometry in
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 3) {
                    if entry.end == nil {
                        Image(systemName: "timer").accessibilityHidden(true)
                    }
                    Text(verbatim: entry.title)
                }.font(.caption.weight(.semibold))
                if geometry.size.height >= 30 {
                    clockTime(entry.start)
                }
                if geometry.size.height >= 44, let end = entry.end {
                    clockTime(end)
                }
            }
            .lineLimit(1).padding(.horizontal, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(tint.opacity(selected ? 0.4 : 0.18))
            .overlay(alignment: .leading) { Rectangle().fill(tint).frame(width: 2) }
            .clipShape(.rect(cornerRadius: 3))
            .overlay {
                if selected {
                    RoundedRectangle(cornerRadius: 3).strokeBorder(Color.accentColor)
                }
            }
            .overlay { activationTarget(details: details) }
        }
        .help(details)
        .focusable()
        .focused($focused)
        .onKeyPress(.return) { select(); open(); return .handled }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: details))
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { select(); open() }
    }

    @ViewBuilder
    private func activationTarget(details: String) -> some View {
        #if os(macOS)
            CalendarClickTarget(details: details, select: { focused = true; select() }, open: open)
        #else
            // A single tap opens the editor; touch has no double click or Force Touch.
            Color.clear
                .contentShape(.rect(cornerRadius: 3))
                .onTapGesture { select(); open() }
                .hoverEffect(.highlight)
        #endif
    }

    private func clockTime(_ date: Date) -> some View {
        ViewThatFits(in: .horizontal) {
            Text(date, style: .time).fixedSize()
            Text(
                date,
                format: .verbatim(
                    "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)",
                    timeZone: timeZone,
                    calendar: .current
                )
            ).fixedSize()
            Color.clear.frame(width: 0, height: 0)
        }.font(.caption2).monospacedDigit()
    }
}

#if os(macOS)
    private struct CalendarClickTarget: NSViewRepresentable {
        let details: String
        let select: () -> Void
        let open: () -> Void

        func makeNSView(context _: Context) -> ClickView {
            let view = ClickView()
            view.pressureConfiguration = NSPressureConfiguration(pressureBehavior: .primaryDeepClick)
            return view
        }

        func updateNSView(_ view: ClickView, context _: Context) {
            view.toolTip = details
            view.select = select
            view.open = open
        }

        final class ClickView: NSView {
            var select: (() -> Void)?
            var open: (() -> Void)?

            override func acceptsFirstMouse(for _: NSEvent?) -> Bool {
                true
            }

            override func mouseDown(with _: NSEvent) {
                select?()
            }

            override func mouseUp(with event: NSEvent) {
                if event.clickCount == 2, bounds.contains(convert(event.locationInWindow, from: nil)) {
                    open?()
                }
            }

            override func quickLook(with _: NSEvent) {
                open?()
            }

            override func pressureChange(with event: NSEvent) {
                if event.stage == 2 {
                    open?()
                }
            }
        }
    }
#endif
