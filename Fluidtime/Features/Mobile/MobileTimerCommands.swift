#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    /// Hardware keyboard commands for iPad, listed in the system keyboard shortcut overlay and menu bar.
    struct MobileTimerCommands: Commands {
        @FocusedValue(\.workspaceStore) private var store

        private var isAvailable: Bool {
            store?.isConnected == true && store?.destination == nil && store?.isBusy == false
        }

        var body: some Commands {
            CommandMenu(Text(.workspaceTimer)) {
                Button(store?.active == nil ? .startTimer : .stopTimer) {
                    store?.send(.view(store?.active == nil ? .startTapped : .stopTapped))
                }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(!isAvailable || (store?.active == nil && store?.lastSynced == nil))
                Button(.refreshTimeEntries) { store?.send(.view(.refreshTapped)) }
                    .keyboardShortcut("r")
                    .disabled(!isAvailable)
            }
        }
    }
#endif
