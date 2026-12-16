import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

extension AppFeatureTests {
    private var calendarDraft: EntryEditorFeature.State {
        let blank = TimeEntry(id: id.uuidString, start: date.addingTimeInterval(-3600), end: date,
                              description: nil, projectId: nil, taskId: nil, organizationId: member.organization.id,
                              userId: user.id, billable: false, tags: [])
        return EntryEditorFeature.State(draft: EntryDraft(entry: blank), entry: blank,
                                        connection: connection, membership: member, projects: [],
                                        surface: .calendar, isNew: true)
    }

    @Test func `dragging and dismissing a calendar draft never contacts Solidtime`() async {
        let draft = calendarDraft
        let store = TestStore(initialState: state) { AppFeature() } withDependencies: {
            $0.uuid = .constant(id)
        }
        let interval = DateInterval(start: draft.entry.start, end: date)
        await store.send(.view(.calendarRangeSelected(interval))) { $0.destination = .editor(draft) }
        await store.send(.destination(.presented(.editor(.view(.deleteConfirmed)))))
        await store.send(.destination(.presented(.editor(.view(.cancelTapped)))))
        await store.receive(.destination(.dismiss)) { $0.destination = nil }
        await store.finish()
    }

    @Test func `saving a calendar draft posts the edited range once and keeps the timer running`() async {
        let running = entry(id: "running")
        var editor = calendarDraft
        editor.draft.description = "Planning"
        editor.draft.end = date.addingTimeInterval(-300)
        let saved = entry(id: "saved", end: editor.draft.end, description: "Planning")
        var initial = state
        initial.data.active = running
        initial.data.entries = [running]
        initial.destination = .editor(editor)
        let calls = LockIsolated<[String]>([])
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.date.now = date
            $0.continuousClock = TestClock()
            $0.solidtime.activeEntry = { _ in calls.withValue { $0.append("read") }; return running }
            $0.solidtime.createCompleted = { _, membership, draft, interval in
                calls.withValue { $0.append("create") }
                #expect(membership.id == "member")
                #expect(draft.description == saved.description)
                #expect(interval.start == saved.start)
                #expect(interval.end == saved.end)
                return saved
            }
        }
        var saving = editor
        saving.isSaving = true
        await store.send(.destination(.presented(.editor(.view(.saveTapped))))) {
            $0.destination = .editor(saving)
        }
        await store.receive(.destination(.presented(.editor(.saveResponse(.success(saved)))))) {
            $0.destination = .editor(editor)
        }
        await store.receive(.destination(.presented(.editor(.delegate(.saved(saved)))))) {
            $0.destination = nil
            $0.data.entries.append(saved)
        }
        await store.finish()
        #expect(calls.value == ["read", "create"])
    }
}
