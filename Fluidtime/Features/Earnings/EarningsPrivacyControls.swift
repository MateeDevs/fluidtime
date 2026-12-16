import ComposableArchitecture
import SwiftUI

@ViewAction(for: EarningsFeature.self)
struct EarningsPrivacyControls: View {
    let store: StoreOf<EarningsFeature>
    let surface: EarningsFeature.Surface

    var body: some View {
        HStack {
            if store.showsProgress {
                ProgressView().controlSize(.small).accessibilityHidden(true)
            }
            Button {
                send(store.surface == surface ? .conceal(surface) : .reveal(surface))
            } label: {
                Label(store.surface == surface ? .earningsConceal : .earningsReveal,
                      systemImage: store.surface == surface ? "eye.slash" : "touchid")
            }
            .labelStyle(.titleAndIcon)
            .disabled(store.accountScope.isEmpty || store.operation != nil)
            if store.showsProgress {
                Text(store.pendingSurface == nil ? .editorSaving : .earningsUnlocking)
                    .font(.callout).foregroundStyle(.secondary)
            }
        }
    }
}
