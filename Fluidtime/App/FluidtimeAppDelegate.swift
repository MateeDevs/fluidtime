import AppKit
import ComposableArchitecture
import KeyboardShortcuts
import Observation

/// Synchronization follows the application lifetime, including while the menu panel is closed.
@MainActor
final class FluidtimeAppDelegate: NSObject, NSApplicationDelegate {
    let store: StoreOf<AppFeature>

    @Dependency(\.updates) private var updates
    private let spotlightIndexer: RecentEntrySpotlightIndexer
    private var didStart = false
    private var isLoginItem = false

    override init() {
        #if FLUIDTIME_ALPHA
            do {
                let alpha = try AlphaEnvironment()
                store = Store(initialState: AppFeature.State()) { AppFeature() } withDependencies: {
                    alpha.configure(&$0)
                }
            } catch {
                preconditionFailure("Invalid built-in Alpha configuration: \(error)")
            }
        #else
            store = Store(initialState: AppFeature.State()) { AppFeature() }
        #endif
        spotlightIndexer = RecentEntrySpotlightIndexer(store: store)
        super.init()
        TimerIntentController.shared = TimerIntentController(store: store)
    }

    func applicationDidFinishLaunching(_: Notification) {
        isLoginItem = ApplicationLaunch.isLoginItem(NSAppleEventManager.shared().currentAppleEvent)
        AppWindows.shared.configure(store: store)
        spotlightIndexer.start()
        for name in [NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.willSleepNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(lockEarnings), name: name, object: nil
            )
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refreshAfterWake), name: NSWorkspace.didWakeNotification, object: nil
        )
        beginStartup()
    }

    private func beginStartup() {
        guard !didStart else { return }
        didStart = true
        if UpdatesConfiguration.isEnabled {
            updates.start()
        }
        KeyboardShortcuts.onKeyUp(for: .openFluidtime) { [weak self] in
            self?.store.send(.interface(.toggleMenuBar))
        }
        KeyboardShortcuts.onKeyUp(for: .toggleFluidtimeTimer) { [weak self] in
            self?.store.send(.interface(.toggleTimer))
        }
        store.send(.interface(.start))
        observeTheme()
        if !isLoginItem {
            store.send(.interface(.openPrimaryInterface))
        }
    }

    private func observeTheme() {
        let theme = withObservationTracking {
            store.theme
        } onChange: { [weak self] in
            Task { @MainActor in self?.observeTheme() }
        }
        NSApp.appearance = switch theme {
        case .auto: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }

    func applicationWillTerminate(_: Notification) {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        if didStart {
            KeyboardShortcuts.removeHandler(for: .openFluidtime)
            KeyboardShortcuts.removeHandler(for: .toggleFluidtimeTimer)
        }
        store.send(.interface(.shutdown))
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        guard didStart else {
            isLoginItem = false
            beginStartup()
            return false
        }
        store.send(.interface(.openPrimaryInterface))
        return true
    }

    @objc private func refreshAfterWake(_: Notification) {
        store.send(.refreshRequested(full: true))
    }

    @objc private func lockEarnings(_: Notification) {
        store.send(.earnings(.interface(.lock)))
    }
}
