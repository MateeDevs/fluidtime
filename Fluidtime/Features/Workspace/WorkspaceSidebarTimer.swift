import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct WorkspaceSidebarTimer: View {
    let store: StoreOf<AppFeature>
    let perform: (AppFeature.Action) -> Void

    var body: some View {
        HStack(spacing: 4) {
            NavigationLink(value: WorkspaceFeature.Tab.timer) {
                HStack(spacing: 9) {
                    WorkspaceFeature.Tab.timer.icon
                    VStack(alignment: .leading, spacing: 2) {
                        if let entry = store.active {
                            Text(verbatim: entry.title).help(entry.title)
                                .lineLimit(1)
                            TrackerElapsedTime(start: entry.start, isCompact: true)
                        } else {
                            Text(.workspaceTimer)
                            if !store.description.isEmpty {
                                Text(verbatim: store.description).font(.caption).lineLimit(1)
                                    .help(store.description)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 34, alignment: .leading)
                .contentShape(Rectangle())
            }
            .help(.workspaceTimer)
            Button {
                perform(.view(store.active == nil ? .startTapped : .stopTapped))
            } label: {
                Label(transportTitle, systemImage: store.active == nil ? "play.fill" : "stop.fill")
                    .labelStyle(.iconOnly)
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.borderless)
            .help(transportTitle)
            .disabled(store.isBusy || store.hasModalDestination || (store.active == nil && store.lastSynced == nil))
        }
    }

    private var transportTitle: LocalizedStringResource {
        store.active == nil ? .startTimer : .stopTimer
    }
}
