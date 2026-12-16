import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

extension AppFeatureTests {
    @Test(arguments: [false, true])
    func `split retains confirmed entries when shortening succeeds or fails`(fails: Bool) async throws {
        let original = entry(end: date)
        let split = try #require(SplitEntryFeature.State(entry: original))
        let second = TimeEntry(id: "second", start: split.point, end: date, description: original.description,
                               projectId: nil, taskId: nil, organizationId: "org", userId: "me", billable: false,
                               tags: [])
        let first = entry(end: split.point)
        var initial = state
        initial.data.entries = [original]
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.uuid = .constant(id)
            $0.date.now = date
            $0.continuousClock = TestClock()
            $0.solidtime.matchesCompleted = { _, _, entry in entry == original }
            $0.solidtime.activeEntry = { _ in nil }
            $0.solidtime.createCompleted = { _, member, source, interval in
                #expect(source == original)
                #expect(member.id == "member")
                #expect(interval.start == second.start && interval.end == second.end)
                return second
            }
            $0.solidtime.update = { _, update in
                #expect(update == EntryUpdate(entry: original, memberId: "member", change: .stop(split.point)))
                if fails {
                    throw AppError.http(503)
                }
                return first
            }
        }
        await store.send(.view(.splitTapped(original))) { $0.destination = .splitEntry(split) }
        await store.send(.destination(.presented(.splitEntry(.view(.confirm))))) {
            $0.destination = nil
            $0.workID = self.id
        }
        let failure = fails ? Failure(AppError.message(String(localized: .entrySplitPartial))) : nil
        let saved = fails ? [second] : [second, first]
        await store.receive(.historyCopyFinished(id, saved, failure)) {
            for entry in saved {
                $0.data.apply(entry, at: self.date)
            }
            $0.error = failure?.message
            $0.workID = nil
        }
        await store.finish()
    }
}
