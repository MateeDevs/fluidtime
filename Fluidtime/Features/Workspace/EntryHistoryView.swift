import ComposableArchitecture
import SwiftUI

@ViewAction(for: WorkspaceFeature.self)
struct EntryHistoryView: View {
    @Bindable var store: StoreOf<WorkspaceFeature>
    @FocusedValue(\.historyEditorID) private var focusedEditorID
    let app: StoreOf<AppFeature>
    let data: SessionData
    let preferences: WorkspacePreferences
    let isBusy: Bool

    var body: some View {
        let input = HistoryPresentation.Input(scope: store.accountScope, entries: data.entries,
                                              projects: data.projects, presets: preferences.presets,
                                              filter: store.history, calendar: store.calendar,
                                              day: store.calendar.startOfDay(for: .now))
        let sections = store.historyPresentation?.scope == input.scope ? store.historyPresentation?.sections : nil
        VStack(alignment: .leading, spacing: 12) {
            if store.history.period == .custom {
                CustomPeriodDates(start: $store.history.start, end: $store.history.end)
                    .padding([.top, .horizontal], 16)
                    .disabled(app.destination?.historyEditors != nil)
            }
            if let error = store.exportError {
                Text(error).font(.callout).foregroundStyle(.secondary).padding(.horizontal, 8)
            }
            if let sections, sections.isEmpty {
                ContentUnavailableView {
                    Label(.historyNoEntries, systemImage: "list.bullet.rectangle")
                } description: { Text(data.lastSynced == nil ? .analyticsUnavailable : .historyAdjustFilters) }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(sections ?? []) { group in
                        Section {
                            ForEach(group.rows) { row in
                                historyRow(row)
                            }
                        } header: {
                            Text(group.id, format: .dateTime.weekday(.wide).day().month(.wide).year())
                        }
                        .listSectionSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                #if os(macOS)
                    .contentMargins(.horizontal, 0, for: .scrollContent)
                #endif
            }
        }
        .task(id: input) { await send(.historyInputChanged(input)).finish() }
    }

    @ViewBuilder
    private func historyRow(_ row: HistoryPresentation.Row) -> some View {
        #if os(iOS)
            MobileHistoryRow(row: row, app: app, workspace: store, hasActiveTimer: data.active != nil, isBusy: isBusy)
        #else
            inlineEditingRow(row)
        #endif
    }

    private func inlineEditingRow(_ row: HistoryPresentation.Row) -> some View {
        let id = row.id
        let editor: StoreOf<EntryEditorFeature>? = app.scope(state: \.destination?.historyEditors?.editors[id: id],
                                                             action: \.destination.historyEditors.editors[id: id])
        let canExpand = !isBusy || (app.destination?.historyEditors != nil && !app.isBusy)
        return VStack(alignment: .leading, spacing: 0) {
            EntryHistoryRow(entry: row.entry, project: row.project,
                            isPinned: row.isPinned, hasActiveTimer: data.active != nil,
                            isExpanded: editor != nil, canEdit: editor.map { !$0.isSaving } ?? canExpand,
                            disablesActions: isBusy,
                            edit: {
                                if let editor {
                                    editor.send(.view(.cancelTapped))
                                } else {
                                    app.send(.view(.editTapped(row.entry)))
                                }
                            },
                            start: { send(.startTapped(row.entry)) },
                            pin: { send(.pinTapped(row.entry)) },
                            duplicate: { app.send(.view(.duplicateTapped(row.entry))) },
                            split: { app.send(.view(.splitTapped(row.entry))) },
                            delete: { send(.deleteTapped(row.entry)) })
            if let editor {
                EntryEditorView(store: editor, usesWindowShortcuts: focusedEditorID == id ||
                    app.destination?.historyEditors?.editors.count == 1)
                    .focusedValue(\.historyEditorID, id)
                    .background(.quaternary.opacity(0.35), in: .rect(cornerRadius: 8))
                    .padding(.bottom, 8)
            }
        }
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 0, leading: 14, bottom: 0, trailing: 16))
    }
}

private struct HistoryEditorIDKey: FocusedValueKey {
    typealias Value = String
}

private extension FocusedValues {
    var historyEditorID: String? {
        get { self[HistoryEditorIDKey.self] }
        set { self[HistoryEditorIDKey.self] = newValue }
    }
}
