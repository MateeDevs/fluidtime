import ComposableArchitecture
import SwiftUI

struct WorkspaceActionKey: FocusedValueKey {
    typealias Value = WorkspaceActionKey
    let send: @MainActor (AppFeature.Action) -> Void
}

extension FocusedValues {
    var workspaceAction: WorkspaceActionKey? {
        get { self[WorkspaceActionKey.self] }
        set { self[WorkspaceActionKey.self] = newValue }
    }
}

struct WorkspaceCommands: Commands {
    @FocusedValue(\.workspaceAction) private var target

    private var canUseWorkspace: Bool {
        target != nil
    }

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button(.openSolidtime) { target?.send(.view(.openInstanceTapped)) }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(!canUseWorkspace)
        }
        CommandGroup(after: .textEditing) {
            Button(.commandFind) { target?.send(.workspace(.view(.find))) }
                .keyboardShortcut("f")
                .disabled(!canUseWorkspace)
        }
        CommandGroup(after: .toolbar) {
            ForEach(WorkspaceFeature.Tab.allCases) { tab in
                Button(tab.title) { target?.send(.workspace(.view(.binding(.set(\.tab, tab))))) }
                    .keyboardShortcut(KeyEquivalent(tab.shortcut))
                    .disabled(!canUseWorkspace)
            }
        }
    }
}
