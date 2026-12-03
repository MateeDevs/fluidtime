import ComposableArchitecture
@testable import FluidtimeCore
import Testing

extension AppFeatureTests {
    @Test func `editing history during refresh rejects the late snapshot`() async {
        var initial = state
        let existing = entry(end: date)
        initial.data.entries = [existing]
        initial.workID = id
        initial.isRefreshingEntries = true
        initial.showsProgress = true
        let store = TestStore(initialState: initial) { AppFeature() }
        await store.send(.view(.editTapped(existing))) {
            $0.isRefreshingEntries = false
            $0.workID = nil
            $0.showsProgress = false
            $0.destination = .historyEditors(.init(editors: [EntryEditorFeature.State(
                draft: EntryDraft(entry: existing), entry: existing, connection: self.connection,
                membership: self.member, projects: []
            )]))
        }
        await store.send(.syncResponse(id, .success(.init(connection: connection, data: SessionData(),
                                                          isNewConnection: false))))
        await store.finish()
    }

    @Test func `editing the running timer from the panel stages the first change without a write`() async {
        var initial = state
        let running = entry(end: nil)
        initial.data.active = running
        initial.isMenuBarPresented = true
        let start = running.start.addingTimeInterval(-60)
        let store = TestStore(initialState: initial) { AppFeature() }
        await store.send(.view(.editTapped(running, surface: .timerPanel, change: .start(start)))) {
            var draft = EntryDraft(entry: running)
            draft.start = start
            $0.destination = .editor(EntryEditorFeature.State(
                draft: draft, entry: running, connection: self.connection, membership: self.member,
                projects: [], surface: .timerPanel, focusesDescription: false
            ))
        }
        await store.send(.refreshRequested(full: false))
        await store.send(.interface(.toggleMenuBar)) {
            $0.destination = nil
            $0.isMenuBarPresented = false
        }
    }

    @Test func `closing the main window clears an expanded history draft`() async {
        var initial = state
        let existing = entry(end: date)
        initial.isMainWindowOpen = true
        initial.destination = .historyEditors(.init(editors: [EntryEditorFeature.State(
            draft: EntryDraft(entry: existing), entry: existing,
            connection: connection, membership: member, projects: []
        )]))
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.system.setDockIconVisible = { #expect(!$0) }
        }
        await store.send(.interface(.mainWindowOpenChanged(false))) {
            $0.isMainWindowOpen = false
            $0.destination = nil
        }
        await store.finish()
    }

    @Test func `closing the panel while saving keeps the request alive and surfaces a failure`() async {
        var initial = state
        let running = entry(end: nil)
        initial.isMenuBarPresented = true
        var editor = EntryEditorFeature.State(
            draft: EntryDraft(entry: running), entry: running, connection: connection, membership: member,
            projects: [], surface: .timerPanel
        )
        editor.isSaving = true
        initial.destination = .editor(editor)
        let store = TestStore(initialState: initial) { AppFeature() }
        await store.send(.interface(.toggleMenuBar)) {
            editor.dismissOnFailure = true
            $0.destination = .editor(editor)
            $0.isMenuBarPresented = false
        }
        let failure = Failure(AppError.message("Save failed"))
        await store.send(.destination(.presented(.editor(.saveResponse(.failure(failure)))))) {
            $0.destination = nil
            $0.error = failure.message
        }
    }
}
