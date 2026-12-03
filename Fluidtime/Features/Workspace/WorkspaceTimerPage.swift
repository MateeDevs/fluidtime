import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct WorkspaceTimerPage: View {
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 4) {
                                TrackerStatus(isRunning: store.active != nil)
                                if let active = store.active {
                                    TrackerElapsedTime(entry: active)
                                } else {
                                    Text(verbatim: TrackedTime.clock(0))
                                        .font(.largeTitle.monospacedDigit())
                                }
                            }
                            Spacer()
                            if let entry = store.active, !store.activeInAnotherOrganization {
                                TrackerPinButton(store: store, entry: entry)
                            }
                            TrackerPrimaryButton(store: store, showsFullTitle: true)
                        }
                        Divider()
                        if let active = store.active {
                            runningFields(active)
                        } else {
                            idleFields.disabled(store.isBusy || store.destination != nil)
                        }
                    }.padding(8)
                }
                WorkspaceTimerTotals(store: store)
                if !store.pinnedPresets.isEmpty {
                    PinnedTasksView(store: store)
                }
                recentStarts
            }.padding(16)
        }
    }

    @ViewBuilder
    private func runningFields(_ entry: TimeEntry) -> some View {
        if store.activeInAnotherOrganization {
            Text(entry.title).font(.headline)
            Text(.yourTimerIsRunningInAnotherOrganizationStopItHereOrSelectItsOrganizationToEditIt)
                .foregroundStyle(.secondary)
        } else {
            RunningEntryFields(store: store, entry: entry, surface: .timerWindow, isTimerPage: true)
                .id(entry.id)
        }
    }

    private var idleFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            TimerDescriptionField(text: $store.description, history: store.data.entries,
                                  projects: store.selectableProjects) { store.projectId = $0 }
            ProjectPicker(projects: store.selectableProjects, selected: $store.projectId,
                          currentProject: store.availableProjects.first { $0.id == store.projectId })
        }
    }

    private var recentStarts: some View {
        let entries = store.recentEntries
        return GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                Text(.recentEntries).font(.headline)
                if entries.isEmpty {
                    Text(store
                        .lastSynced == nil ? .yourRecentEntriesWillAppearHere : .yourFinishedEntriesWillAppearHere)
                        .foregroundStyle(.secondary)
                }
                ForEach(entries) { entry in
                    Divider()
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(entry.title).lineLimit(2)
                            ProjectLabel(project: store.data.projects.first { $0.id == entry.projectId },
                                         fallback: entry.projectId == nil ? .noProject : .unavailableProject)
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        let label: LocalizedStringResource = store.active == nil ? .startANewTimerFor(entry.title)
                            : .stopTheCurrentTimerAndStartANewTimerFor(entry.title)
                        Button(.trackerStart) { send(.startRecent(entry)) }
                            .accessibilityLabel(label).help(label)
                            .disabled(store.isBusy || store.destination != nil)
                    }
                }
            }.padding(8).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
