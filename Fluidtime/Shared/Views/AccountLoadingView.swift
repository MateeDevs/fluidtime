import ComposableArchitecture
import SwiftUI

struct AccountLoadingView: View {
    let showsProgress: Bool

    var body: some View {
        VStack(spacing: 8) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable().scaledToFit().frame(width: 56, height: 56)
                .accessibilityHidden(true)
            Text(.fluidtime).font(.headline)
            HStack(spacing: 8) {
                if showsProgress {
                    ProgressView().controlSize(.small).accessibilityHidden(true)
                }
                Text(.accountLoading).foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct AccountLoadingPanel: View {
    let store: StoreOf<AppFeature>
    let finished: () -> Void

    var body: some View {
        AccountLoadingView(showsProgress: store.showsProgress)
            .onChange(of: store.isLoadingAccount, initial: true) { _, loading in
                if !loading {
                    finished()
                }
            }
    }
}
