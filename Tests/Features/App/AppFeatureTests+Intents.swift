import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

extension AppFeatureTests {
    @Test func `intent start stops the running timer before creating a new entry`() async {
        let active = entry(id: "running")
        let stopped = entry(id: active.id, end: date)
        let project = Project(id: "project", name: "Project", color: "#ffffff", isArchived: false, isBillable: true)
        let created = entry(id: "created", project: project.id, description: "Planning")
        let calls = LockIsolated<[String]>([])
        let expectedMember = member
        let now = date
        var initial = state
        initial.data.active = active
        initial.data.entries = [active]
        initial.data.projects = [project]
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.uuid = .constant(id)
            $0.date.now = date
            $0.continuousClock = TestClock()
            $0.solidtime.activeEntry = { _ in active }
            $0.solidtime.update = { _, update in
                #expect(update == EntryUpdate(entry: active, memberId: expectedMember.id, change: .stop(now)))
                calls.withValue { $0.append("stop") }
                return stopped
            }
            $0.solidtime.create = { _, membership, description, selectedProject, start in
                #expect(membership == expectedMember)
                #expect(description == "Planning")
                #expect(selectedProject == project)
                #expect(start == now)
                calls.withValue { $0.append("create") }
                return created
            }
        }
        await store.send(.interface(.startFromIntent(description: "Planning", projectId: project.id))) {
            $0.description = "Planning"
            $0.projectId = project.id
            $0.workID = self.id
        }
        await store.receive(.timerStopped(id, stopped)) { $0.data.applyStoppedTimer(stopped, at: self.date) }
        await store.receive(.mutationResponse(id, .success(.saved(created)))) {
            $0.data.apply(created, at: self.date)
            $0.workID = nil
        }
        #expect(calls.value == ["stop", "create"])
        await store.finish()
    }

    @Test func `intent start is ignored while an operation is in progress`() async {
        var initial = state
        initial.workID = UUID(1)
        let store = TestStore(initialState: initial) { AppFeature() }
        await store.send(.interface(.startFromIntent(description: "Planning", projectId: nil)))
    }
}
