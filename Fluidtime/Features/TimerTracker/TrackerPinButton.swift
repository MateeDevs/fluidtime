import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct TrackerPinButton: View {
    let store: StoreOf<AppFeature>
    let entry: TimeEntry
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isPinned: Bool {
        store.pinnedPresets.contains {
            $0.description == (entry.description ?? "") && $0.projectId == (entry.projectId ?? "")
        }
    }

    var body: some View {
        Button { send(.pinEntry(entry)) } label: {
            Image(systemName: isPinned ? "pin.fill" : "pin")
                .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: isPinned)
        }
        .buttonStyle(.borderless)
        .controlSize(.small)
        .help(isPinned ? .presetsUnpin : .presetsPin)
        .accessibilityLabel(isPinned ? .presetsUnpin : .presetsPin)
        .disabled(store.isBusy || store.destination != nil)
    }
}
