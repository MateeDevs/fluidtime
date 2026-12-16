import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

extension AppFeatureTests {
    @Test func `restoration preserves a newer theme selection`() async {
        var initial = AppFeature.State()
        initial.lifecycle = .restoring(id)
        initial.theme = .light
        let store = TestStore(initialState: initial) {
            AppFeature()
        } withDependencies: {
            $0.preferences.setTheme = { #expect($0 == .dark) }
        }
        await store.send(.view(.binding(.set(\.theme, .dark)))) { $0.theme = .dark }
        await store.send(.restored(id, .init(theme: .light), .success(nil))) {
            $0.lifecycle = .running(self.id)
        }
    }

    @Test func `menu bar appearance preferences persist through dependency`() async {
        let store = TestStore(initialState: state) {
            AppFeature()
        } withDependencies: {
            $0.preferences.setMenuBarShowsClock = { #expect(!$0) }
            $0.preferences.setMenuBarShowsSeconds = { #expect(!$0) }
        }
        await store.send(.view(.binding(.set(\.menuBarShowsClock, false)))) { $0.menuBarShowsClock = false }
        await store.send(.view(.binding(.set(\.menuBarShowsSeconds, false)))) { $0.menuBarShowsSeconds = false }
        await store.finish()
    }

    @Test func `application stores keep dependency overrides isolated`() async throws {
        let firstURLs = LockIsolated<[URL]>([])
        let secondURLs = LockIsolated<[URL]>([])
        let first = Store(initialState: AppFeature.State()) {
            AppFeature()
        } withDependencies: {
            $0.system.openURL = { url in firstURLs.withValue { $0.append(url) } }
        }
        var otherState = AppFeature.State()
        otherState.instanceAddress = "https://example.invalid/solidtime"
        let second = Store(initialState: otherState) {
            AppFeature()
        } withDependencies: {
            $0.system.openURL = { url in secondURLs.withValue { $0.append(url) } }
        }

        await first.send(.view(.openInstanceTapped)).finish()
        await second.send(.view(.openInstanceTapped)).finish()

        #expect(try firstURLs.value == [#require(URL(string: "https://app.solidtime.io"))])
        #expect(try secondURLs.value == [#require(URL(string: "https://example.invalid/solidtime"))])
    }
}
