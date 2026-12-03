import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

extension AppFeatureTests {
    @Test func `only the account footer directs Settings to Account`() async {
        var initial = state
        initial.settingsTab = .tracking
        initial.isMenuBarPresented = true
        let store = TestStore(initialState: initial) { AppFeature() }
        await store.send(.view(.settingsOpened)) { $0.isMenuBarPresented = false }
        await store.send(.view(.accountFooterTapped)) { $0.settingsTab = .account }
        await store.send(.view(.binding(.set(\.settingsTab, .menuBar)))) { $0.settingsTab = .menuBar }
        await store.send(.view(.settingsOpened))
    }

    @Test(arguments: [true, false], [true, false])
    func `leaving Timer discards only unsaved drafts`(_ find: Bool, _ saving: Bool) async {
        var initial = state
        initial.workspace.tab = .timer
        let running = entry(end: nil)
        initial.data.active = running
        var editor = EntryEditorFeature.State(
            draft: EntryDraft(entry: running), entry: running, connection: connection, membership: member,
            projects: [], surface: .timerWindow
        )
        editor.isSaving = saving
        initial.destination = .editor(editor)
        let store = TestStore(initialState: initial) { AppFeature() }
        let tab: WorkspaceFeature.Tab = find ? .history : .overview
        await store.send(.workspace(.view(find ? .find : .binding(.set(\.tab, tab))))) {
            $0.workspace.tab = tab
            if find {
                $0.workspace.searchFocusRequest += 1
            }
            editor.dismissOnFailure = saving
            $0.destination = saving ? .editor(editor) : nil
        }
        if saving {
            let failure = Failure(AppError.message("Save failed"))
            await store.send(.destination(.presented(.editor(.saveResponse(.failure(failure)))))) {
                $0.destination = nil
                $0.error = failure.message
            }
        }
        await store.finish()
    }

    @Test func `workspace opens on Timer`() {
        #expect(state.workspace.tab == .timer)
    }
}
