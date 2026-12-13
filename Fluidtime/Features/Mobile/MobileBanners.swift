#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    /// Errors and timer reminders shown above the current page.
    @ViewAction(for: AppFeature.self)
    struct MobileBanners: View {
        let store: StoreOf<AppFeature>

        var body: some View {
            VStack(spacing: 0) {
                if let error = store.error {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                }
                if let reminder = store.reminder {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(reminder.message, systemImage: "clock.badge.exclamationmark")
                            .fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Button(.stopTimer) { send(.stopTapped) }
                                .buttonStyle(.borderedProminent)
                                .disabled(store.isBusy || store.destination != nil)
                            Button(.reminderDismiss) { send(.dismissReminder) }
                                .buttonStyle(.bordered)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                }
            }
            .background(.bar)
        }
    }
#endif
