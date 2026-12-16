import ComposableArchitecture
import SwiftUI

@ViewAction(for: WorkspaceFeature.self)
struct HistoryFilterControls: View {
    @Bindable var store: StoreOf<WorkspaceFeature>
    let projects: [Project]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                InlineSearchField(
                    title: .historySearch,
                    text: $store.history.search,
                    focusRequest: store.searchFocusRequest
                )
                ProjectPicker(projects: projects, selected: $store.history.projectId, allowsAllProjects: true,
                              showsLabel: false)
                    .frame(maxWidth: 250)
                Picker(.historyBillability, selection: $store.history.billability) {
                    ForEach(HistoryFilter.Billability.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .labelsHidden()
                .help(.historyBillability)
                .fixedSize()
                Button {
                    store.history = HistoryFilter(start: store.history.start, end: store.history.end)
                } label: {
                    Label(.historyResetFilters, systemImage: "arrow.uturn.backward.circle")
                        .labelStyle(.iconOnly)
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.borderless)
                .help(.historyResetFilters)
                .disabled(store.history.search.isEmpty && store.history.projectId == "all"
                    && store.history.billability == .all && store.history.period == .month)
            }
            if store.history.period == .custom {
                CustomPeriodDates(start: $store.history.start, end: $store.history.end)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(.historyFilters)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
