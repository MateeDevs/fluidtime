import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct ReadyTrackerView: View {
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TrackerStatus(isRunning: false)
            descriptionField
            HStack(spacing: 12) {
                ProjectPicker(projects: store.selectableProjects, selected: $store.projectId,
                              currentProject: store.data.projects.first { $0.id == store.projectId })
                TrackerPrimaryButton(store: store)
            }
        }
    }

    private var descriptionField: some View {
        TextField(String(localized: .whatAreYouWorkingOn), text: $store.description)
            .textFieldStyle(.roundedBorder)
            .accessibilityLabel(.description)
    }
}
