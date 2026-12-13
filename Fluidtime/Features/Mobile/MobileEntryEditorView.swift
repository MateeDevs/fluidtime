#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    /// Edits a time entry in a sheet: medium and large detents on iPhone, a form sheet on iPad.
    @ViewAction(for: EntryEditorFeature.self)
    struct MobileEntryEditorView: View {
        @Bindable var store: StoreOf<EntryEditorFeature>

        var body: some View {
            NavigationStack {
                Form {
                    Section {
                        TextField(.description, text: $store.draft.description, axis: .vertical)
                            .lineLimit(2 ... 6)
                    }
                    Section {
                        ProjectPicker(projects: store.selectableProjects, selected: Binding(
                            get: { store.draft.projectId }, set: { send(.projectChanged($0)) }
                        ), currentProject: store.projects.first { $0.id == store.draft.projectId })
                        Toggle(.historyBillable, isOn: Binding(
                            get: { store.billable }, set: { send(.billableChanged($0)) }
                        ))
                    } footer: {
                        Text(.editorBillableHelp)
                    }
                    Section {
                        EntryDateTimeFields(title: .editorStart, timestamp: $store.draft.start)
                        if store.draft.end != nil {
                            EntryDateTimeFields(title: .editorEnd, timestamp: Binding(
                                get: { store.draft.end ?? store.draft.start },
                                set: { send(.binding(.set(\.draft.end, $0))) }
                            ))
                        }
                    }
                    if let error = store.error {
                        Section {
                            Label(error, systemImage: "exclamationmark.triangle")
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .disabled(store.isSaving)
                .navigationTitle(Text(.editEntry))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(.cancel) { send(.cancelTapped) }.disabled(store.isSaving)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if store.showsProgress {
                            ProgressView().accessibilityLabel(.editorSaving)
                        } else {
                            Button(.saveChanges) { send(.saveTapped) }.disabled(store.isSaving)
                        }
                    }
                }
            }
            .presentationDetents([.medium, .large])
            .presentationSizing(.form)
            .interactiveDismissDisabled(store.isSaving)
        }
    }
#endif
