import ComposableArchitecture
import SwiftUI

struct EntryActionMenu: View {
    let entry: TimeEntry
    let isPinned: Bool
    let hasActiveTimer: Bool
    let canEdit: Bool
    let disablesActions: Bool
    let perform: (AppFeature.Action) -> Void
    let edit: () -> Void

    var body: some View {
        Button(.editEntry, systemImage: "pencil", action: edit).disabled(!canEdit)
        Button(hasActiveTimer ? .historySwitchTimer : .startTimer, systemImage: "play.fill", action: start)
            .disabled(disablesActions)
        Divider()
        moreActions
    }

    func start() {
        perform(.workspace(.view(.startTapped(entry))))
    }

    var moreButton: some View {
        Menu {
            moreActions
        } label: {
            Label(.historyEntryActions, systemImage: "ellipsis")
                .labelStyle(.iconOnly)
                .frame(width: 24, height: 24)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(.historyEntryActions)
        .disabled(disablesActions)
    }

    var moreActions: some View {
        Group {
            Button {
                perform(.workspace(.view(.pinTapped(entry))))
            } label: {
                Label(isPinned ? .presetsUnpin : .presetsPin, systemImage: isPinned ? "pin.slash" : "pin")
            }
            Button(.entryDuplicate, systemImage: "plus.square.on.square") { perform(.view(.duplicateTapped(entry))) }
                .disabled(entry.end == nil)
            Button(.entrySplit, systemImage: "scissors") { perform(.view(.splitTapped(entry))) }
                .disabled(SplitEntryFeature.State(entry: entry) == nil)
            Divider()
            Button(.entryDelete, role: .destructive) {
                perform(.workspace(.view(.deleteTapped(entry))))
            }
        }
        .disabled(disablesActions)
    }
}
