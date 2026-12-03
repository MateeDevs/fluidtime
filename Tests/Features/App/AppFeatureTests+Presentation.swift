import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

extension AppFeatureTests {
    @Test func `presentation prevents conflicting account changes and refreshes`() async {
        var initial = state
        let existing = entry(end: date)
        initial.data.entries = [existing]
        let store = TestStore(initialState: initial) { AppFeature() }
        await store.send(.view(.disconnectTapped)) {
            $0.destination = .disconnect(AppFeature.disconnectConfirmation())
        }
        await store.send(.view(.editTapped(existing)))
        await store.send(.view(.connectTapped))
        await store.send(.refreshRequested(full: false))
        await store.send(.destination(.dismiss)) { $0.destination = nil }
        await store.finish()
    }

    @Test func `calendar opens a completed entry and closes its popover when the main window closes`() async {
        var initial = state
        let existing = entry(end: date)
        initial.data.entries = [existing]
        initial.isMainWindowOpen = true
        let editor = EntryEditorFeature.State(
            draft: EntryDraft(entry: existing), entry: existing, connection: connection,
            membership: member, projects: [], surface: .calendar
        )
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.system.setDockIconVisible = { _ in }
        }
        await store.send(.view(.editTapped(existing, surface: .calendar))) { $0.destination = .editor(editor) }
        await store.send(.interface(.mainWindowOpenChanged(false))) {
            $0.isMainWindowOpen = false
            $0.destination = nil
        }
        #expect(!store.state.showsDockIcon)
        await store.finish()
    }

    @Test func `editor cancel dismisses through parent presentation`() async {
        var initial = state
        let existing = entry(end: date)
        initial.data.entries = [existing]
        let editor = EntryEditorFeature.State(
            draft: EntryDraft(entry: existing), entry: existing,
            connection: connection, membership: member, projects: []
        )
        let store = TestStore(initialState: initial) { AppFeature() }
        await store.send(.view(.editTapped(existing))) { $0.destination = .historyEditors(.init(editors: [editor])) }
        await store.send(.historyEditor(existing.id, .view(.cancelTapped))) { $0.destination = nil }
        await store.finish()
    }

    @Test func `saving one expanded row preserves the other draft`() async {
        var initial = state
        let existing = entry(end: date)
        let saved = TimeEntry(
            id: existing.id, start: existing.start, end: date, description: "Updated",
            projectId: nil, taskId: nil, organizationId: "org", userId: "me", billable: false, tags: []
        )
        let other = entry(id: "other", end: date)
        initial.data.entries = [existing, other]
        var otherEditor = EntryEditorFeature.State(draft: EntryDraft(entry: other), entry: other,
                                                   connection: connection, membership: member, projects: [])
        let editor = EntryEditorFeature.State(
            draft: EntryDraft(entry: existing), entry: existing,
            connection: connection, membership: member, projects: []
        )
        let store = TestStore(initialState: initial) {
            AppFeature()
        } withDependencies: {
            $0.date.now = date
            $0.continuousClock = TestClock()
            $0.solidtime.activeEntry = { _ in nil }
            $0.solidtime.update = { _, _ in saved }
        }
        await store.send(.view(.editTapped(other))) {
            $0.destination = .historyEditors(.init(editors: [otherEditor]))
        }
        await store.send(.historyEditor(other.id, .view(.binding(.set(\.draft.description, "Unsaved"))))) {
            otherEditor.draft.description = "Unsaved"
            $0.destination = .historyEditors(.init(editors: [otherEditor]))
        }
        await store.send(.view(.editTapped(existing))) { $0.destination = .historyEditors(.init(editors: [
            otherEditor,
            editor
        ])) }
        await store.send(.historyEditor(existing.id, .view(.saveTapped))) {
            var saving = editor
            saving.isSaving = true
            $0.destination = .historyEditors(.init(editors: [otherEditor, saving]))
        }
        await store.receive(.historyEditor(existing.id, .saveResponse(.success(saved)))) {
            $0.destination = .historyEditors(.init(editors: [otherEditor, editor]))
        }
        await store.receive(.historyEditor(existing.id, .delegate(.saved(saved)))) {
            $0.data.apply(saved, at: self.date)
            $0.destination = .historyEditors(.init(editors: [otherEditor]))
        }
        await store.send(.refreshRequested(full: false))
        await store.send(.historyEditor(other.id, .view(.cancelTapped))) { $0.destination = nil }
        await store.finish()
    }

    @Test func `shutdown cancels editor and ignores non cooperative response`() async throws {
        var initial = state
        let existing = entry(end: date)
        initial.data.entries = [existing]
        let continuation = LockIsolated<CheckedContinuation<TimeEntry, Never>?>(nil)
        let editor = EntryEditorFeature.State(
            draft: EntryDraft(entry: existing), entry: existing,
            connection: connection, membership: member, projects: []
        )
        let store = TestStore(initialState: initial) {
            AppFeature()
        } withDependencies: {
            $0.date.now = date
            $0.continuousClock = TestClock()
            $0.solidtime.activeEntry = { _ in nil }
            $0.solidtime.update = { _, _ in
                await withCheckedContinuation { continuation.setValue($0) }
            }
        }
        await store.send(.view(.editTapped(existing))) { $0.destination = .historyEditors(.init(editors: [editor])) }
        await store.send(.historyEditor(existing.id, .view(.saveTapped))) {
            var saving = editor
            saving.isSaving = true
            $0.destination = .historyEditors(.init(editors: [saving]))
        }
        let pending = try #require(continuation.value)
        await store.send(.interface(.shutdown)) { $0.destination = nil }
        pending.resume(returning: existing)
        await Task.megaYield()
        await store.finish()
    }
}

private extension AppFeature.Action {
    static func historyEditor(_ id: String, _ action: EntryEditorFeature.Action) -> Self {
        .destination(.presented(.historyEditors(.editors(.element(id: id, action: action)))))
    }
}
