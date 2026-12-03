import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct RunningEntryFields: View {
    let store: StoreOf<AppFeature>
    let entry: TimeEntry
    let surface: EntryEditorFeature.Surface
    var isTimerPage = false
    @FocusState private var isTitleFocused: Bool
    @State private var editsTitle = false

    private var editor: StoreOf<EntryEditorFeature>? {
        guard store.destination?.editor?.surface == surface,
              store.destination?.editor?.entry.id == entry.id else { return nil }
        return store.scope(state: \.destination?.editor, action: \.destination.editor)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if isTimerPage {
                TimerDescriptionField(text: pageDescription, history: store.data.entries,
                                      projects: store.selectableProjects, selectProject: selectSuggestedProject)
                Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 8) {
                    GridRow {
                        Text(.project)
                        projectPicker
                    }
                    GridRow {
                        Text(.editorStart)
                        startFields
                    }
                    GridRow {
                        Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        billableToggle
                    }
                }
            } else {
                titleField
                HStack(spacing: 8) {
                    projectPicker
                    startFields
                        .labelStyle(.iconOnly)
                        .fixedSize()
                }
                billableToggle
            }
            if let editor {
                EntryEditorActions(store: editor)
            }
        }
        .disabled(store.isBusy || (editor == nil && store.destination != nil) || editor?.isSaving == true)
        .onChange(of: editor != nil) { _, isEditing in
            if !isEditing {
                editsTitle = false
            }
        }
    }

    private var projectPicker: some View {
        ProjectPicker(projects: store.selectableProjects, selected: projectSelection,
                      currentProject: store.availableProjects.first { $0.id == projectSelection.wrappedValue },
                      showsLabel: false)
    }

    private var startFields: some View {
        EntryDateTimeFields(title: .editorStart, timestamp: startTime)
            .labelsHidden()
    }

    private var billableToggle: some View {
        Toggle(.historyBillable, isOn: billability)
            .help(.editorBillableHelp)
    }

    @ViewBuilder
    private var titleField: some View {
        if let editor, editsTitle || editor.focusesDescription {
            TextField(String(localized: .description), text: Binding(get: { editor.draft.description }, set: {
                editor.send(.view(.binding(.set(\.draft.description, $0))))
            }))
            .textFieldStyle(.roundedBorder)
            .focused($isTitleFocused)
            .defaultFocus($isTitleFocused, true)
        } else {
            Button {
                if editor == nil {
                    send(.editTapped(entry, surface: surface))
                }
                editsTitle = true
            } label: {
                HStack(spacing: 6) {
                    Text(entry.title).lineLimit(2)
                    Image(systemName: "pencil").accessibilityHidden(true)
                }
                .font(.headline)
            }
            .buttonStyle(.borderless)
            .keyboardShortcut("e")
            .help(.editEntry)
            .accessibilityHint(.editEntry)
        }
    }

    private func selectSuggestedProject(_ id: String) {
        if projectSelection.wrappedValue != id {
            projectSelection.wrappedValue = id
        }
    }

    private var pageDescription: Binding<String> {
        Binding(get: { editor?.draft.description ?? entry.description ?? "" }, set: { value in
            if editor == nil {
                send(.editTapped(entry, surface: surface))
            }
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
