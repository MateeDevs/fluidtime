import ComposableArchitecture
import SwiftUI

struct WorkspaceStoreKey: FocusedValueKey {
    typealias Value = StoreOf<AppFeature>
}

extension FocusedValues {
    var workspaceStore: StoreOf<AppFeature>? {
        get { self[WorkspaceStoreKey.self] }
        set { self[WorkspaceStoreKey.self] = newValue }
    }
}

struct WorkspaceCommands: Commands {
    @FocusedValue(\.workspaceStore) private var store

    private var canUseWorkspace: Bool {
        store?.isConnected == true && store?.destination == nil
    }

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button(.openSolidtime) { store?.send(.view(.openInstanceTapped)) }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(!canUseWorkspace)
        }
        CommandGroup(after: .textEditing) {
            Button(.commandFind) { store?.send(.workspace(.view(.find))) }
                .keyboardShortcut("f")
                .disabled(!canUseWorkspace)
        }
        CommandGroup(after: .toolbar) {
            ForEach(WorkspaceFeature.Tab.allCases) { tab in
                Button(tab.title) { store?.send(.workspace(.view(.binding(.set(\.tab, tab))))) }
                    .keyboardShortcut(KeyEquivalent(tab.shortcut))
                    .disabled(!canUseWorkspace)
            }
        }
    }
}
