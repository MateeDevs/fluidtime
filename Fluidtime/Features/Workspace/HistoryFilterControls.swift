import ComposableArchitecture
import SwiftUI

@ViewAction(for: WorkspaceFeature.self)
struct HistoryFilterControls: View {
    @Bindable var store: StoreOf<WorkspaceFeature>
    let projects: [Project]

    var body: some View {
        Form {
            ProjectPicker(projects: projects, selected: $store.history.projectId, allowsAllProjects: true)
            Picker(.historyBillability, selection: $store.history.billability) {
                ForEach(HistoryFilter.Billability.allCases, id: \.self) { Text($0.title).tag($0) }
            }
        }
        #if os(macOS)
            .padding(16)
            .frame(width: 300)
        #endif
    }
}
