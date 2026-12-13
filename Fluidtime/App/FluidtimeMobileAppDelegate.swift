#if os(iOS)
    import ComposableArchitecture
    import UIKit

    /// Owns the single root store on iPhone and iPad, mirroring the macOS application delegate.
    @MainActor
    final class FluidtimeMobileAppDelegate: NSObject, UIApplicationDelegate {
        let store: StoreOf<AppFeature>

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
            super.init()
        }

        func application(
            _: UIApplication, didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]? = nil
        ) -> Bool {
            store.send(.interface(.start))
            return true
        }

        func applicationWillTerminate(_: UIApplication) {
            store.send(.interface(.shutdown))
        }

        func applicationProtectedDataWillBecomeUnavailable(_: UIApplication) {
            store.send(.earnings(.interface(.lock)))
        }
    }
#endif
