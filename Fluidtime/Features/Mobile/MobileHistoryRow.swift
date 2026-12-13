#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    /// A history row for touch: tap to edit, swipe to start or delete, and long press for every action.
    struct MobileHistoryRow: View {
        let row: HistoryPresentation.Row
        let app: StoreOf<AppFeature>
        let workspace: StoreOf<WorkspaceFeature>
        let hasActiveTimer: Bool
        let isBusy: Bool

        private var entry: TimeEntry {
            row.entry
        }

        private var startTitle: LocalizedStringResource {
            hasActiveTimer ? .stopTheCurrentTimerAndStartANewTimerFor(entry.title) : .startANewTimerFor(entry.title)
        }

        var body: some View {
            Button(action: edit) {
                EntryHistoryDetails(entry: entry, project: row.project)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hoverEffect(.highlight)
            .accessibilityHint(Text(.editEntry))
            .disabled(isBusy)
            .swipeActions(edge: .leading) {
                Button(action: start) { Label(startTitle, systemImage: "play.fill") }
                    .tint(.accentColor)
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button(role: .destructive, action: delete) { Label(.entryDelete, systemImage: "trash") }
                Button(action: pin) { pinLabel }
                    .tint(.orange)
            }
            .contextMenu {
                Button(action: edit) { Label(.editEntry, systemImage: "pencil") }
                Button(action: start) { Label(startTitle, systemImage: "play.fill") }
                Button(action: pin) { pinLabel }
                Button(.entryDuplicate, systemImage: "plus.square.on.square") {
                    app.send(.view(.duplicateTapped(entry)))
                }
                .disabled(entry.end == nil)
                Button(.entrySplit, systemImage: "scissors") { app.send(.view(.splitTapped(entry))) }
                    .disabled(SplitEntryFeature.State(entry: entry) == nil)
                Divider()
                Button(role: .destructive, action: delete) { Label(.entryDelete, systemImage: "trash") }
            }
        }

        private var pinLabel: some View {
            Label(row.isPinned ? .presetsUnpin : .presetsPin, systemImage: row.isPinned ? "pin.slash" : "pin")
        }

        private func edit() {
            app.send(.view(.editTapped(entry, surface: .sheet)))
        }

        private func start() {
            workspace.send(.view(.startTapped(entry)))
        }

        private func pin() {
            workspace.send(.view(.pinTapped(entry)))
        }

        private func delete() {
            workspace.send(.view(.deleteTapped(entry)))
        }
    }
#endif
