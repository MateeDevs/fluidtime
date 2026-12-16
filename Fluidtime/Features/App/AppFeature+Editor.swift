import ComposableArchitecture
import Foundation

extension AppFeature {
    func prepareCalendarEntry(_ interval: DateInterval, state: inout State) {
        guard state.canChangeAccount, interval.duration > 0, let connection = state.connection,
              let membership = state.data.membership, let user = state.user else { return }
        let entry = TimeEntry(id: uuid().uuidString, start: interval.start, end: interval.end,
                              description: nil, projectId: nil, taskId: nil, organizationId: membership.organization.id,
                              userId: user.id, billable: false, tags: [])
        state.destination = .editor(EntryEditorFeature.State(
            draft: EntryDraft(entry: entry), entry: entry, connection: connection, membership: membership,
            projects: state.availableProjects, hiddenProjectIDs: state.hiddenProjectIDs, surface: .calendar, isNew: true
        ))
    }

    func editEntry(
        _ entry: TimeEntry, surface: EntryEditorFeature.Surface,
        change: EntryEditorFeature.InitialChange?, state: inout State
    ) -> Effect<Action> {
        guard !state.isBusy, let connection = state.connection,
              state.destination == nil || (surface == .history && state.destination?.historyEditors != nil),
              state.data.entries.contains(where: { $0.id == entry.id }) || state.active?.id == entry.id
        else { return .none }
        if surface == .timerPanel || surface == .timerWindow {
            guard state.active?.id == entry.id, !state.activeInAnotherOrganization else { return .none }
        }
        do {
            let membership = try state.data.ownedMembership(for: entry)
            var draft = EntryDraft(entry: entry)
            switch change {
            case let .project(id): draft.projectId = id
            case let .start(date): draft.start = date
            case let .billable(value): draft.billableOverride = value
            case nil: break
            }
            let editor = EntryEditorFeature.State(
                draft: draft, entry: entry, connection: connection,
                membership: membership, projects: state.availableProjects, hiddenProjectIDs: state.hiddenProjectIDs,
                surface: surface, focusesDescription: change == nil
            )
            if surface == .history {
                var history = state.destination?.historyEditors ?? HistoryEditorsFeature.State()
                guard history.editors[id: entry.id] == nil else { return .none }
                history.editors.append(editor)
                state.destination = .historyEditors(history)
            } else {
                state.destination = .editor(editor)
            }
            return .none
        } catch {
            state.error = error.localizedDescription
            return .none
        }
    }

    func handleHistoryEditor(
        _ id: String, action: EntryEditorFeature.Action, state: inout State
    ) -> Effect<Action> {
        guard var history = state.destination?.historyEditors,
              let editor = history.editors[id: id] else { return .none }
        switch action {
        case .view(.cancelTapped) where !editor.isSaving: break
        case let .delegate(.saved(entry)): applyEditedEntry(entry, to: &state)
        case let .saveResponse(.failure(error)) where editor.dismissOnFailure: state.error = error.message
        default: return .none
        }
        history.editors.remove(id: id)
        state.destination = history.editors.isEmpty ? nil : .historyEditors(history)
        return .none
    }

    func applyEditedEntry(_ entry: TimeEntry, to state: inout State) {
        state.data.apply(entry, at: now)
        state.reminder = nil
        if state.active?.id == entry.id {
            state.description = entry.description ?? ""
            state.projectId = entry.projectId ?? ""
        }
    }
}

extension AppFeature.State {
    mutating func cancelInlineEditor(on surface: EntryEditorFeature.Surface) {
        if surface == .history, var history = destination?.historyEditors {
            history.editors.removeAll { !$0.isSaving }
            for id in history.editors.ids {
                history.editors[id: id]?.dismissOnFailure = true
            }
            destination = history.editors.isEmpty ? nil : .historyEditors(history)
            return
        }
        guard var editor = destination?.editor, editor.surface == surface else { return }
        if editor.isSaving {
            editor.dismissOnFailure = true
            destination = .editor(editor)
        } else {
            destination = nil
        }
    }
}
