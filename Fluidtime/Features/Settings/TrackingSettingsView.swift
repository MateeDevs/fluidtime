import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct TrackingSettingsView: View {
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        Form {
            Section {
                if store.isConnected {
                    Picker(
                        .trackTimeIn,
                        selection: $store.data.selectedMembershipId.sending(\.view.selectMembership)
                    ) {
                        ForEach(store.memberships) { membership in
                            Text(membership.organization.name).tag(membership.id)
                        }
                    }
                    .disabled(!store.canChangeAccount)
                    if store.showsProgress {
                        ProgressView().controlSize(.small).accessibilityLabel(.updatingSolidtime)
                    }
                } else {
                    Button(.connectYourAccountInTheAccountTabToChooseAnOrganization) {
                        store.settingsTab = .account
                    }
                }
            } header: {
                Text(.organization)
            } footer: {
                if store.isConnected, let reason = store.accountSettingsLockReason { Text(reason) }
            }
            if store.isConnected {
                VisibleProjectsSettingsSection(store: store)
            }
            if let user = store.user {
                Section {
                    LabeledContent(String(localized: .timeZone), value: user.timezone)
                    LabeledContent(String(localized: .weekStartsOn), value: user.localizedWeekStart)
                } header: {
                    Text(.timeTotals)
                } footer: {
                    Text(.trackingTotalsHelp)
                }
            }
            if let error = store.error {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .formStyle(.grouped)
    }
}
