import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct SettingsView: View {
    typealias Page = AppFeature.SettingsTab
    @Bindable var store: StoreOf<AppFeature>
    @State var search = ""

    var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            sidebar
                .frame(minWidth: 190, idealWidth: 210, maxWidth: 260)
                .toolbar(removing: .sidebarToggle)
                .navigationSplitViewColumnWidth(min: 190, ideal: 210, max: 260)
        } detail: {
            SettingsPage(store: store)
                .navigationTitle(Text(store.settingsTab.title))
        }
        .frame(minWidth: 740, idealWidth: 780, minHeight: 500, idealHeight: 580)
        .onChange(of: store.settingsTab) { search = "" }
        .background { SettingsWindowObserver(store: store) }
        .confirmationDialog($store.scope(state: \.destination?.disconnect, action: \.destination.disconnect))
    }

    private var sidebar: some View {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let results = Page.allCases.compactMap { page in
            page.match(query).map { (page: page, label: $0) }
        }
        return List(selection: Binding<Page?>(get: { store.settingsTab }, set: {
            if let page = $0 {
                store.settingsTab = page
                search = ""
            }
        })) {
            if query.isEmpty {
                row(.account)
                SidebarHeading(title: .settingsApp)
                row(.general)
                row(.menuBar)
                row(.shortcuts)
                SidebarHeading(title: .settingsWorkspace)
                row(.tracking)
                row(.schedule)
                row(.reminders)
                row(.earnings)
            } else if results.isEmpty {
                Text(.settingsNoMatches)
                    .foregroundStyle(.secondary)
                    .selectionDisabled()
            } else {
                ForEach(results, id: \.page) { result in row(result.page, match: result.label) }
            }
        }
        .listStyle(.sidebar)
        .searchable(text: $search, placement: .sidebar)
        .onSubmit(of: .search) {
            if !query.isEmpty, let page = results.first?.page {
                store.settingsTab = page
                search = ""
            }
        }
    }

    private func row(_ page: Page, match: String? = nil) -> some View {
        HStack(spacing: 9) {
            page.icon
            VStack(alignment: .leading, spacing: 2) {
                Text(page.title)
                    .fontWeight(store.settingsTab == page ? .semibold : .regular)
                Group {
                    if let match, match != String(localized: page.title) {
                        Text(verbatim: match).lineLimit(2).help(match)
                    } else if page == .account {
                        if let user = store.user {
                            Text(user.name).help(user.name).accessibilityLabel(.connectedAs(user.name))
                        } else {
                            Text(.settingsDisconnected)
                        }
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }.lineLimit(1)
        }
        .padding(.vertical, page == .account ? 7 : 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .tag(page)
    }
}

struct SettingsPage: View {
    let store: StoreOf<AppFeature>

    var body: some View {
        switch store.settingsTab {
        case .account: AccountSettingsView(store: store)
        case .general: GeneralSettingsView(store: store)
        case .menuBar: MenuBarSettingsView(store: store)
        case .shortcuts: ShortcutSettingsView()
        case .tracking: TrackingSettingsView(store: store)
        case .schedule, .reminders: WorkspaceSettingsView(store: store)
        case .earnings: EarningsSettingsView(store: store)
        }
    }
}
