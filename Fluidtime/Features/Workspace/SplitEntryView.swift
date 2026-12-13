import ComposableArchitecture
import SwiftUI

@ViewAction(for: SplitEntryFeature.self)
struct SplitEntryView: View {
    @Bindable var store: StoreOf<SplitEntryFeature>

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(.entrySplit).font(.title2.bold())
            Text(verbatim: store.entry.title).font(.headline)
            if let end = store.entry.end {
                Text(store.entry.start ..< end, format: .interval.month().day().hour().minute().second())
                    .foregroundStyle(.secondary)
            }
            EntryDateTimeFields(title: .entrySplitAt, timestamp: $store.point, range: store.range)
            Text(store.point, format: .dateTime.month().day().hour().minute().second()).monospacedDigit()
            HStack {
                Spacer()
                Button(.cancel) { send(.cancel) }.keyboardShortcut(.cancelAction)
                Button(.entrySplit) { send(.confirm) }.keyboardShortcut(.defaultAction)
                    .disabled(!store.range.contains(store.point))
            }
        }
        .padding(20)
        #if os(macOS)
            .frame(width: 400)
        #else
            .presentationDetents([.medium, .large])
            .presentationSizing(.form)
        #endif
    }
}
