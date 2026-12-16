import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct RunningEntryFields: View {
    let store: StoreOf<AppFeature>
    let entry: TimeEntry
    let surface: EntryEditorFeature.Surface
    @Environment(\.calendar) private var calendar
    @FocusState private var isTitleFocused: Bool
    @State private var timeStatus = TimeInputStatus.valid
    @State private var fieldRevision = 0

    private var editor: StoreOf<EntryEditorFeature>? {
        guard store.destination?.editor?.surface == surface,
              store.destination?.editor?.entry.id == entry.id else { return nil }
        return store.scope(state: \.destination?.editor, action: \.destination.editor)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if surface == .timerWindow, editor == nil {
                editButton
            } else {
                fields
            }
            if let editor {
                EntryEditorActions(store: editor, timeStatus: timeStatus)
            }
        }
        .onPreferenceChange(TimeInputStatus.self) { timeStatus = $0 }
        .disabled(store.isBusy || (editor == nil && store.destination != nil))
    }

    private var fields: some View {
        EntryEditFields(
            projects: store.selectableProjects,
            currentProject: store.availableProjects.first { $0.id == projectSelection.wrappedValue },
            projectID: projectSelection, billable: billability, start: startTime,
            compactPanel: surface == .timerPanel
        ) {
            if surface == .timerPanel {
                panelDescription
            } else {
                TimerDescriptionField(text: descriptionText, projectID: projectSelection.wrappedValue,
                                      history: store.data.entries,
                                      projects: store.selectableProjects, selectProject: selectSuggestedProject)
            }
        }
        .id(fieldRevision)
        .onChange(of: editor != nil) { _, editing in
            // Clear uncommitted text, including invalid times, when a draft closes.
            if !editing { fieldRevision += 1 }
        }
    }

    @ViewBuilder
    private var panelDescription: some View {
        if let editor {
            TextField(String(localized: .description), text: descriptionText)
                .textFieldStyle(.roundedBorder)
                .focused($isTitleFocused)
                .defaultFocus($isTitleFocused, editor.focusesDescription)
                .accessibilityLabel(.description)
        } else {
            editButton
        }
    }

    private var editButton: some View {
        Button {
            send(.editTapped(entry, surface: surface))
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(verbatim: entry.title).lineLimit(2)
                    Image(systemName: "pencil").accessibilityHidden(true)
                }
                .font(.headline)
                if surface == .timerWindow {
                    HStack(spacing: 12) {
                        ProjectLabel(project: store.availableProjects.first { $0.id == entry.projectId },
                                     fallback: entry.projectId == nil ? .noProject : .unavailableProject)
                            .lineLimit(1)
                        Text(entry.billable ? .historyBillable : .historyNonBillable)
                        Spacer(minLength: 0)
                        HStack(spacing: 4) {
                            Text(.editorStart)
                            if !calendar.isDateInToday(entry.start) {
                                Text(entry.start, style: .date)
                            }
                            Text(entry.start, style: .time)
                        }.fixedSize()
                    }
                    .font(.callout)
                    .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .keyboardShortcut("e")
        .help(.editEntry)
        .accessibilityHint(.editEntry)
    }

    private func selectSuggestedProject(_ id: String) {
        if projectSelection.wrappedValue != id {
            projectSelection.wrappedValue = id
        }
    }

    private var descriptionText: Binding<String> {
        Binding(get: { editor?.draft.description ?? entry.description ?? "" }, set: { value in
            editor?.send(.view(.binding(.set(\.draft.description, value))))
        })
    }

    private var projectSelection: Binding<String> {
        Binding(get: { editor?.draft.projectId ?? entry.projectId ?? "" }, set: { id in
            if let editor {
                editor.send(.view(.projectChanged(id)))
            } else if id != (entry.projectId ?? "") {
                send(.editTapped(entry, surface: surface, change: .project(id)))
            }
        })
    }

    private var startTime: Binding<Date> {
        Binding(get: { editor?.draft.start ?? entry.start }, set: { date in
            if let editor {
                editor.send(.view(.binding(.set(\.draft.start, date))))
            } else if date != entry.start {
                send(.editTapped(entry, surface: surface, change: .start(date)))
            }
        })
    }

    private var billability: Binding<Bool> {
        Binding(get: { editor?.billable ?? entry.billable }, set: { value in
            if let editor {
                editor.send(.view(.billableChanged(value)))
            } else if value != entry.billable {
                send(.editTapped(entry, surface: surface, change: .billable(value)))
            }
        })
    }
}
