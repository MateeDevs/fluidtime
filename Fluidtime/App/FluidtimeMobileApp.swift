#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    @main
    struct FluidtimeMobileApp: App {
        @UIApplicationDelegateAdaptor(FluidtimeMobileAppDelegate.self) private var delegate
        @Environment(\.scenePhase) private var scenePhase

        private var store: StoreOf<AppFeature> {
            delegate.store
        }

        var body: some Scene {
            WindowGroup {
                MobileRootView(store: store)
            }
            .onChange(of: scenePhase) { previous, phase in
                switch phase {
                case .active where previous == .background:
                    // iOS suspends the polling timer in the background, so catch up when returning.
                    store.send(.refreshRequested(full: true))
                case .inactive where store.earnings.operation == nil, .background:
                    // Hide the private rate and earnings before the app switcher captures a snapshot. The
                    // biometric prompt itself makes the scene inactive, so keep a pending check alive until
                    // the app actually leaves the foreground.
                    store.send(.earnings(.interface(.lock)))
                default:
                    break
                }
            }
            .commands {
                WorkspaceCommands()
                MobileTimerCommands()
            }
        }
    }
#endif
