import ComposableArchitecture
import SwiftUI

struct AccountLoadingView: View {
    let showsProgress: Bool

    var body: some View {
        VStack(spacing: 8) {
            appIcon.accessibilityHidden(true)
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

    @ViewBuilder
    private var appIcon: some View {
        #if os(macOS)
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable().scaledToFit().frame(width: 56, height: 56)
        #else
            Image(systemName: "timer").font(.largeTitle).foregroundStyle(.tint)
        #endif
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
