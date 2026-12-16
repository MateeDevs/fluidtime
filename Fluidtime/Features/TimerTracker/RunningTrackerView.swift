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
            let editor = store.destination?.editor
            let start = editor?.surface == .timerPanel ? editor?.draft.start ?? entry.start : entry.start
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    TrackerElapsedTime(start: start)
                    Spacer(minLength: 0)
                    TrackerPrimaryButton(store: store)
                }
                VStack(alignment: .leading, spacing: 10) {
                    TrackerElapsedTime(start: start)
                    TrackerPrimaryButton(store: store)
                }
            }
            if store.activeInAnotherOrganization {
                Text(entry.title).lineLimit(2)
            }
        }
    }
}
