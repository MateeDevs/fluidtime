import SwiftUI

struct EntryEditFields<Description: View>: View {
    let projects: [Project]
    let currentProject: Project?
    @Binding var projectID: String
    @Binding var billable: Bool
    @Binding var start: Date
    var end: Binding<Date>?
    var compactPanel = false
    @ViewBuilder let description: Description
    @State private var sideBySide = false

    var body: some View {
        if compactPanel {
            VStack(alignment: .leading, spacing: 8) {
                description
                HStack(spacing: 8) {
                    project
                    EntryDateTimeFields(title: .editorStart, timestamp: $start)
                        .labelsHidden().labelStyle(.iconOnly).fixedSize()
                }
                billability
            }
        } else {
            let layout = sideBySide
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 24))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            layout {
                VStack(alignment: .leading, spacing: 10) {
                    description
                    HStack(spacing: 12) {
                        project
                        billability
                    }
                }
                times
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: Bool.self) { $0.size.width >= 660 } action: { sideBySide = $0 }
        }
    }

    private var project: some View {
        ProjectPicker(projects: projects, selected: $projectID, currentProject: currentProject, showsLabel: false)
    }

    private var billability: some View {
        Toggle(.historyBillable, isOn: $billable)
            .fixedSize()
            .help(.editorBillableHelp)
    }

    private var times: some View {
        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
            GridRow {
                Text(.editorStart).foregroundStyle(.secondary)
                EntryDateTimeFields(title: .editorStart, timestamp: $start).labelsHidden()
            }
            if let end {
                GridRow {
                    Text(.editorEnd).foregroundStyle(.secondary)
                    EntryDateTimeFields(title: .editorEnd, timestamp: end).labelsHidden()
                }
            }
        }
        .fixedSize()
    }
}
