import ComposableArchitecture
import SwiftUI

@ViewAction(for: EntryEditorFeature.self)
struct EntryEditorView: View {
    @Bindable var store: StoreOf<EntryEditorFeature>
    var usesWindowShortcuts = true
    @FocusState private var isDescriptionFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField(.description, text: $store.draft.description, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2 ... 4)
                .focused($isDescriptionFocused)
            ProjectPicker(projects: store.selectableProjects, selected: Binding(
                get: { store.draft.projectId }, set: { send(.projectChanged($0)) }
            ), currentProject: store.projects.first { $0.id == store.draft.projectId })
            Toggle(.historyBillable, isOn: Binding(
                get: { store.billable }, set: { send(.billableChanged($0)) }
            ))
            .help(.editorBillableHelp)
            EntryDateTimeFields(title: .editorStart, timestamp: $store.draft.start)
            if store.draft.end != nil {
                EntryDateTimeFields(title: .editorEnd, timestamp: Binding(
                    get: { store.draft.end ?? store.draft.start },
                    set: { send(.binding(.set(\.draft.end, $0))) }
                ))
            }
            EntryEditorActions(store: store, usesWindowShortcuts: usesWindowShortcuts)
        }
        .disabled(store.isSaving)
        .defaultFocus($isDescriptionFocused, true)
        .padding(12)
    }
}

@ViewAction(for: EntryEditorFeature.self)
struct EntryEditorActions: View {
    let store: StoreOf<EntryEditorFeature>
    var usesWindowShortcuts = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let error = store.error {
                Label { Text(error) } icon: { Image(systemName: "exclamationmark.triangle") }
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                if store.showsProgress {
                    ProgressView().controlSize(.small).accessibilityLabel(.editorSaving)
                }
                Spacer()
                Button(.cancel) { send(.cancelTapped) }.keyboardShortcut(usesWindowShortcuts ? .cancelAction : nil)
                Button(.saveChanges) { send(.saveTapped) }
                    .keyboardShortcut(usesWindowShortcuts ? .defaultAction : nil)
                    .buttonStyle(.borderedProminent)
            }
        }
        .disabled(store.isSaving)
    }
}
