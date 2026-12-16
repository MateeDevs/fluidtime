import ComposableArchitecture
import SwiftUI

@ViewAction(for: WorkspaceFeature.self)
struct EntryHistoryView: View {
    @Bindable var store: StoreOf<WorkspaceFeature>
    @FocusedValue(\.historyEditorID) private var focusedEditorID
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let perform: (AppFeature.Action) -> Void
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
        VStack(alignment: .leading, spacing: 0) {
            HistoryFilterControls(store: store, projects: data.projects)
                .disabled(app.hasModalDestination)
            if let error = store.exportError {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout).padding(.horizontal, 16).padding(.bottom, 8)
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
                            HistoryDayHeader(group: group, today: input.day)
                        }
                        .listSectionSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                // AppKit draws the floating row shadow outside the header, even with section separators hidden.
                .overlayPreferenceValue(HistoryHeaderEdges.self) { edges in
                    GeometryReader { geometry in
                        ForEach(edges.indices, id: \.self) { index in
                            Color(nsColor: .textBackgroundColor)
                                .frame(height: 2)
                                .offset(y: geometry[edges[index]].y + 3)
                        }
                    }
                    .clipped()
                    .allowsHitTesting(false)
                }
                .contentMargins(.horizontal, 0, for: .scrollContent)
            }
        }
        .task(id: input) { await send(.historyInputChanged(input)).finish() }
    }

    private func historyRow(_ row: HistoryPresentation.Row) -> some View {
        let id = row.id
        let editor: StoreOf<EntryEditorFeature>? = app.scope(state: \.destination?.historyEditors?.editors[id: id],
                                                             action: \.destination.historyEditors.editors[id: id])
        let actions = EntryActionMenu(
            entry: row.entry, isPinned: row.isPinned, hasActiveTimer: data.active != nil,
            canEdit: !isBusy, disablesActions: isBusy, perform: perform,
            edit: { app.send(.view(.editTapped(row.entry))) }
        )
        return ZStack(alignment: .topLeading) {
            if let editor {
                EntryEditorView(store: editor, usesWindowShortcuts: focusedEditorID == id, historyActions: actions)
                    .focusedValue(\.historyEditorID, id)
                    .background(.quaternary.opacity(0.45), in: .rect(cornerRadius: 10))
                    .padding(.vertical, 4)
                    .contextMenu { actions.moreActions }
                    .transition(.opacity)
            } else {
                EntryHistoryRow(project: row.project, actions: actions)
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: editor != nil)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8))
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

private struct HistoryDayHeader: View {
    @Environment(\.calendar) private var calendar
    let group: HistoryPresentation.Section
    let today: Date

    var body: some View {
        let date = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)
        let currentYear = calendar.isDate(group.id, equalTo: today, toGranularity: .year)
        HStack {
            Text(group.id, format: currentYear ? date : date.year())
            Spacer()
            if group.rows.contains(where: { $0.entry.end == nil }) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    subtotal(at: context.date)
                }
            } else {
                subtotal(at: .now)
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, EntryHistoryRow.actionWidth + 12)
        .font(.headline)
        .foregroundStyle(.primary)
        .padding(.vertical, 8)
        .background(.primary.opacity(0.065), in: .rect(cornerRadius: 7))
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .background(Color(nsColor: .textBackgroundColor).padding(-8))
        .anchorPreference(key: HistoryHeaderEdges.self, value: .bottom) { [$0] }
        .accessibilityAddTraits(.isHeader)
    }

    private func subtotal(at now: Date) -> some View {
        Text(TrackedTime.clock(group.trackedTime(at: now)))
            .monospacedDigit()
            .help(.historyGroupHelp)
            .accessibilityHint(.historyGroupHelp)
    }
}

private struct HistoryHeaderEdges: PreferenceKey {
    static let defaultValue: [Anchor<CGPoint>] = []

    static func reduce(value: inout [Anchor<CGPoint>], nextValue: () -> [Anchor<CGPoint>]) {
        value += nextValue()
    }
}
