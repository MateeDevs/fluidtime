import SwiftUI

struct TimerDescriptionField: View {
    @Binding var text: String
    let history: [TimeEntry]
    let projects: [Project]
    let selectProject: (String) -> Void

    @FocusState private var focused: Bool
    @State private var searching = false
    @State private var highlighted: TimerDescriptionSuggestion?

    var body: some View {
        let options = searching && focused
            ? TimerDescriptionSuggestion.matches(text, history: history, projects: projects) : []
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
            ForEach(options) { suggestion in
                Button { choose(suggestion) } label: {
                    HStack {
                        Text(verbatim: suggestion.description)
                        Spacer()
                        ProjectLabel(project: projects.first { $0.id == suggestion.projectID }, fallback: .noProject)
                            .foregroundStyle(.secondary)
                    }
                    .lineLimit(1).padding(5).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .background(highlighted == suggestion ? Color.accentColor.opacity(0.18) : .clear,
                            in: RoundedRectangle(cornerRadius: 4))
                .accessibilityAddTraits(highlighted == suggestion ? .isSelected : [])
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
