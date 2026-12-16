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
                        SidebarIcon.account
                        VStack(alignment: .leading, spacing: 2) {
                            let name = store.user?.name ?? String(localized: .account)
                            Text(verbatim: name).font(.body.weight(.medium)).help(name)
                            if let organization = store.data.membership?.organization.name {
                                Text(verbatim: organization).font(.caption).foregroundStyle(.secondary)
                                    .help(organization)
                            }
                        }
                        .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
