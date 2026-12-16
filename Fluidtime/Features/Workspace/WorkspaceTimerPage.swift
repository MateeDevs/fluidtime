import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct WorkspaceTimerPage: View {
    @Bindable var store: StoreOf<AppFeature>

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let layout = geometry.size.width >= 800
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 24))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: 20))
            ScrollView {
                layout {
                    VStack(alignment: .leading, spacing: 20) {
                        tracker
                        WorkspaceTimerTotals(store: store)
                    }
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 20) {
                        if !store.pinnedPresets.isEmpty {
                            PinnedTasksView(store: store)
                        }
                        RecentEntriesView(store: store)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: 1120)
                .padding(20)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var tracker: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        TrackerStatus(isRunning: store.active != nil)
                        if let active = store.active {
                            let editor = store.destination?.editor
                            TrackerElapsedTime(start: editor?.surface == .timerWindow
                                ? editor?.draft.start ?? active.start : active.start)
                        } else {
                            Text(verbatim: TrackedTime.clock(0))
                                .font(.system(.largeTitle, design: .rounded).weight(.medium).monospacedDigit())
                        }
                    }
                    Spacer()
                    if let entry = store.active, !store.activeInAnotherOrganization {
                        TrackerPinButton(store: store, entry: entry)
                    }
                    TrackerPrimaryButton(store: store, showsFullTitle: true)
                }
                if let active = store.active {
                    runningFields(active)
                } else {
                    idleFields.disabled(store.isBusy || store.destination != nil)
                }
            }.padding(8)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: store.active != nil)
    }

    @ViewBuilder
    private func runningFields(_ entry: TimeEntry) -> some View {
        if store.activeInAnotherOrganization {
            Text(entry.title).font(.headline)
            Text(.yourTimerIsRunningInAnotherOrganizationStopItHereOrSelectItsOrganizationToEditIt)
                .foregroundStyle(.secondary)
        } else {
            RunningEntryFields(store: store, entry: entry, surface: .timerWindow)
                .id(entry.id)
        }
    }

    private var idleFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            TimerDescriptionField(text: $store.description, projectID: store.projectId, history: store.data.entries,
                                  projects: store.selectableProjects) { store.projectId = $0 }

            ProjectPicker(projects: store.selectableProjects, selected: $store.projectId,
                          currentProject: store.availableProjects.first { $0.id == store.projectId })
        }
    }
}
