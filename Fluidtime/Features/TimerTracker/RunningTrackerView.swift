import ComposableArchitecture
import SwiftUI

struct RunningTrackerView: View {
    let store: StoreOf<AppFeature>
    let entry: TimeEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            compactLayout
            if store.activeInAnotherOrganization {
                Text(.yourTimerIsRunningInAnotherOrganizationStopItHereOrSelectItsOrganizationToEditIt)
                    .font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                RunningEntryFields(store: store, entry: entry,
                                   surface: .timerPanel)
                    .id(entry.id)
            }
        }
    }

    private var compactLayout: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                TrackerStatus(isRunning: true)
                Spacer()
                editingControls
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    TrackerElapsedTime(entry: entry)
                    Spacer(minLength: 0)
                    TrackerPrimaryButton(store: store)
                }
                VStack(alignment: .leading, spacing: 10) {
                    TrackerElapsedTime(entry: entry)
                    TrackerPrimaryButton(store: store)
                }
            }
            if store.activeInAnotherOrganization {
                Text(entry.title).lineLimit(2)
            }
        }
    }

    @ViewBuilder
    private var editingControls: some View {
        if !store.activeInAnotherOrganization {
            TrackerPinButton(store: store, entry: entry)
        }
    }
}
