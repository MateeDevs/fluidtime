import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct WorkspaceSidebarTimer: View {
    let store: StoreOf<AppFeature>

    var body: some View {
        HStack(spacing: 4) {
            NavigationLink(value: WorkspaceFeature.Tab.timer) {
                HStack(spacing: 8) {
                    Image(systemName: WorkspaceFeature.Tab.timer.symbol)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        if let entry = store.active {
                            Text(verbatim: entry.title)
                                .lineLimit(1)
                            TrackerElapsedTime(entry: entry, isCompact: true)
                        } else {
                            Text(.workspaceTimer)
                            if store.description.isEmpty {
                                Text(.workspaceTimerReady).font(.caption)
                            } else {
                                Text(verbatim: store.description).font(.caption).lineLimit(1)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .help(.workspaceTimer)
            Button {
                send(store.active == nil ? .startTapped : .stopTapped)
            } label: {
                Label(transportTitle, systemImage: store.active == nil ? "play.fill" : "stop.fill")
                    .labelStyle(.iconOnly)
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.borderless)
            .help(transportTitle)
            .disabled(store.isBusy || store.destination != nil || (store.active == nil && store.lastSynced == nil))
        }
    }

    private var transportTitle: LocalizedStringResource {
        store.active == nil ? .startTimer : .stopTimer
    }
}
