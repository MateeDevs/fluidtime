import SwiftUI

struct TimerDescriptionField: View {
    @Binding var text: String
    let projectID: String
    let history: [TimeEntry]
    let projects: [Project]
    let selectProject: (String) -> Void

    @FocusState private var focused: Bool
    @State var searching = false
    @State private var highlighted: TimerDescriptionSuggestion?

    var body: some View {
        let options = searching
            ? TimerDescriptionSuggestion.matches(text, projectID: projectID, history: history, projects: projects) : []
        VStack(alignment: .leading, spacing: 4) {
            Text(.description).font(.caption).foregroundStyle(.secondary)
            TextField(String(localized: .whatAreYouWorkingOn), text: Binding(get: { text }, set: {
                text = $0
                highlighted = nil
                searching = true
            }))
            .textFieldStyle(.roundedBorder)
            .accessibilityLabel(.description)
            .focused($focused)
            .onKeyPress(keys: [.upArrow, .downArrow, .escape, .return]) { press in
                handle(press.key, options: options)
            }
            if !options.isEmpty {
                TimerSuggestionDropdown(options: options, projects: projects, highlighted: $highlighted, choose: choose)
                    .padding(.top, 2)
            }
        }
        .onChange(of: focused) { _, value in
            if !value {
                searching = false
            }
        }
    }

    private func handle(_ key: KeyEquivalent, options: [TimerDescriptionSuggestion]) -> KeyPress.Result {
        guard !options.isEmpty else { return .ignored }
        let index = options.firstIndex { $0 == highlighted }
        switch key {
        case .escape: searching = false
        case .return:
            if let suggestion = TimerDescriptionSuggestion.confirmed(in: options, highlighted: highlighted) {
                choose(suggestion)
            }
        case .downArrow: highlighted = options[((index ?? -1) + 1) % options.count]
        case .upArrow: highlighted = options[((index ?? 0) + options.count - 1) % options.count]
        default: return .ignored
        }
        return .handled
    }

    private func choose(_ suggestion: TimerDescriptionSuggestion) {
        text = suggestion.description
        selectProject(suggestion.projectID ?? "")
        searching = false
        focused = true
    }
}

struct TimerSuggestionDropdown: View {
    let options: [TimerDescriptionSuggestion]
    let projects: [Project]
    @Binding var highlighted: TimerDescriptionSuggestion?
    let choose: (TimerDescriptionSuggestion) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(.timerSuggestions)
                .font(.caption.weight(.medium)).foregroundStyle(.secondary)
                .padding(.horizontal, 8).padding(.vertical, 4)
            let selected = TimerDescriptionSuggestion.confirmed(in: options, highlighted: highlighted)
            ForEach(options) { suggestion in
                Button { choose(suggestion) } label: {
                    HStack(spacing: 12) {
                        Text(verbatim: suggestion.description)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ProjectLabel(project: projects.first { $0.id == suggestion.projectID })
                            .font(.callout).foregroundStyle(.secondary)
                            .frame(minWidth: 100, maxWidth: 150, alignment: .leading)
                    }
                    .lineLimit(1).padding(.horizontal, 8).padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(suggestion.description)
                .focusable(false)
                .onHover { inside in
                    if inside { highlighted = suggestion }
                }
                .background(selected == suggestion ? Color.accentColor.opacity(0.18) : .clear,
                            in: RoundedRectangle(cornerRadius: 5))
                .accessibilityAddTraits(selected == suggestion ? .isSelected : [])
            }
        }
        .padding(5)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 9))
    }
}
