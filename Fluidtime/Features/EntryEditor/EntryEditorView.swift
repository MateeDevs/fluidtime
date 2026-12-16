import ComposableArchitecture
import SwiftUI

@ViewAction(for: EntryEditorFeature.self)
struct EntryEditorView: View {
    @Bindable var store: StoreOf<EntryEditorFeature>
    var usesWindowShortcuts = true
    var historyActions: EntryActionMenu?
    @FocusState private var isDescriptionFocused: Bool
    @State private var timeStatus = TimeInputStatus.valid

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            EntryEditFields(
                projects: store.selectableProjects,
                currentProject: store.projects.first { $0.id == store.draft.projectId },
                projectID: Binding(get: { store.draft.projectId }, set: { send(.projectChanged($0)) }),
                billable: Binding(get: { store.billable }, set: { send(.billableChanged($0)) }),
                start: $store.draft.start, end: endTime
            ) {
                TextField(.description, text: $store.draft.description, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1 ... 4)
                    .focused($isDescriptionFocused)
                    .accessibilityLabel(.description)
            }
            EntryEditorActions(store: store, usesWindowShortcuts: usesWindowShortcuts,
                               historyActions: historyActions, timeStatus: timeStatus)
        }
        .onPreferenceChange(TimeInputStatus.self) { timeStatus = $0 }
        .disabled(store.isSaving)
        .defaultFocus($isDescriptionFocused, true)
        .padding(12)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(store.isNew ? .editorNewEntry : .editTimeEntry)
    }

    private var endTime: Binding<Date>? {
        guard store.draft.end != nil else { return nil }
        return Binding(
            get: { store.draft.end ?? store.draft.start },
            set: { send(.binding(.set(\.draft.end, $0))) }
        )
    }
}

@ViewAction(for: EntryEditorFeature.self)
struct EntryEditorActions: View {
    let store: StoreOf<EntryEditorFeature>
    var usesWindowShortcuts = true
    var historyActions: EntryActionMenu?
    let timeStatus: TimeInputStatus
    @State private var confirmingDelete = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if timeStatus == .invalid {
                Label(.editorTimeInvalid, systemImage: "exclamationmark.triangle").font(.callout)
            } else if let error = store.error {
                Label { Text(error) } icon: { Image(systemName: "exclamationmark.triangle") }
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                if store.surface == .history || store.surface == .calendar {
                    duration
                } else if store.draft.start != store.entry.start {
                    Text(.editorDurationPreview).font(.caption).foregroundStyle(.secondary)
                }
                if store.showsProgress {
                    ProgressView().controlSize(.small).accessibilityLabel(.editorSaving)
                }
                Spacer()
                if store.surface == .calendar, !store.isNew {
                    deleteButton
                }
                historyActions?.moreButton
                Button(.cancel) { send(.cancelTapped) }.keyboardShortcut(usesWindowShortcuts ? .cancelAction : nil)
                Button(store.isNew ? .editorSave : .saveChanges) { send(.saveTapped) }
                    .keyboardShortcut(usesWindowShortcuts ? .defaultAction : nil)
                    .buttonStyle(.borderedProminent)
                    .disabled(timeStatus != .valid)
            }
        }
        .disabled(store.isSaving)
    }

    private var deleteButton: some View {
        Button(role: .destructive) { confirmingDelete = true } label: {
            Label(.entryDelete, systemImage: "trash").labelStyle(.iconOnly)
        }
        .help(.entryDelete)
        .alert(Text(.entryDelete), isPresented: $confirmingDelete) {
            Button(.entryDelete, role: .destructive) { send(.deleteConfirmed) }
            Button(.cancel, role: .cancel) {}
        } message: {
            Text(verbatim: store.entry.title + "\n\n" + String(localized: store.entry.end == nil
                    ? .entryDeleteRunningHelp : .entryDeleteHelp))
        }
    }

    @ViewBuilder
    private var duration: some View {
        if let end = store.draft.end {
            let seconds = end.timeIntervalSince(store.draft.start)
            if seconds > 0 {
                let value = TrackedTime.clock(seconds)
                Text(value)
                    .font(.headline.monospacedDigit())
                    .accessibilityLabel(.elapsedTime(value))
                    .contentTransition(.numericText(value: seconds))
                    .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: seconds)
            }
        } else {
            TrackerElapsedTime(start: store.draft.start, isCompact: true).foregroundStyle(.tint)
        }
    }
}
