#if os(macOS)
    import ComposableArchitecture
    import SwiftUI

    @ViewAction(for: AppFeature.self)
    struct WorkspaceAccountFooter: View {
        let store: StoreOf<AppFeature>
        @Environment(\.openSettings) private var openSettings

        var body: some View {
            VStack(spacing: 0) {
                Divider()
                HStack(spacing: 8) {
                    Button {
                        send(.accountFooterTapped)
                        openSettings()
                    } label: {
                        HStack {
                            Image(systemName: "person.crop.circle").accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.user?.name ?? String(localized: .account)).font(.headline)
                                if let organization = store.data.membership?.organization.name {
                                    Text(verbatim: organization).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .accessibilityHint(Text(.settings))
                    .help(.settings)
                    Button { send(.openInstanceTapped) } label: {
                        Label(.openSolidtime, systemImage: "arrow.up.right.square")
                            .labelStyle(.iconOnly)
                            .frame(width: 24, height: 24)
                    }
                    .help(.openSolidtime)
                }
                .buttonStyle(.borderless)
                .padding(12)
            }
        }
    }
#endif
