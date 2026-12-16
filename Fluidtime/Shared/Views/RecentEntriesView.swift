import ComposableArchitecture
import SwiftUI

struct RecentEntriesView: View {
    let store: StoreOf<AppFeature>
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let entries = store.recentEntries
        return VStack(alignment: .leading, spacing: 0) {
            Text(.recentEntries)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 6)
            if entries.isEmpty {
                Text(
                    store.lastSynced == nil
                        ? .yourRecentEntriesWillAppearHere
                        : .yourFinishedEntriesWillAppearHere
                )
                .font(.callout).foregroundStyle(.secondary)
            }
            ForEach(entries) { entry in
                RecentEntryRow(store: store, entry: entry)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: entries.map(\.id))
    }
}

@ViewAction(for: AppFeature.self)
private struct RecentEntryRow: View {
    let store: StoreOf<AppFeature>
    let entry: TimeEntry

    var body: some View {
        let startLabel: LocalizedStringResource = store.active == nil
            ? .startANewTimerFor(entry.title) : .stopTheCurrentTimerAndStartANewTimerFor(entry.title)
        let project = store.data.projects.first { $0.id == entry.projectId }
        let fallback: LocalizedStringResource = entry.projectId == nil ? .noProject : .unavailableProject
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.title).lineLimit(2)
                ProjectLabel(project: project, fallback: fallback)
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            Button {
                send(.startRecent(entry))
            } label: {
                Image(systemName: "play.fill")
                    .frame(width: 20, height: 22)
            }
            .buttonStyle(.borderless)
            .help(startLabel)
            .accessibilityLabel(startLabel)
            .accessibilityValue(project?.name ?? String(localized: fallback))
        }
        .padding(.vertical, 7)
        .disabled(store.isBusy || store.destination != nil)
    }
}
