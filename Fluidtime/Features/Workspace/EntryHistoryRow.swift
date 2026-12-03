import SwiftUI

struct EntryHistoryRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let entry: TimeEntry
    let project: Project?
    let isPinned: Bool
    let hasActiveTimer: Bool
    let isExpanded: Bool
    let canEdit: Bool
    let disablesActions: Bool
    let edit: () -> Void
    let start: () -> Void
    let pin: () -> Void
    let delete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: edit) {
                HStack(spacing: 8) {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.forward")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    entryDetails
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!canEdit)
            .help(isExpanded ? .editorCollapse : .editEntry)
            .accessibilityHint(isExpanded ? .editorCollapse : .editEntry)
            rowActions.disabled(disablesActions)
        }
        .padding(.vertical, 12)
    }

    private var rowActions: some View {
        HStack(spacing: 12) {
            Button(action: pin) {
                Image(systemName: isPinned ? "pin.fill" : "pin")
                    .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: isPinned)
            }
            .help(isPinned ? .presetsUnpin : .presetsPin)
            .accessibilityLabel(isPinned ? .presetsUnpin : .presetsPin)
            Button(action: start) { Image(systemName: "play.fill") }
                .help(hasActiveTimer ? .stopTheCurrentTimerAndStartANewTimerFor(entry.title) :
                    .startANewTimerFor(entry.title))
                .accessibilityLabel(hasActiveTimer ? .stopTheCurrentTimerAndStartANewTimerFor(entry.title) :
                    .startANewTimerFor(entry.title))
            Menu {
                Button(.entryDelete, role: .destructive, action: delete)
            } label: { Label(.historyEntryActions, systemImage: "ellipsis.circle").labelStyle(.iconOnly) }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help(.historyEntryActions)
        }
        .buttonStyle(.borderless)
    }

    private var entryDetails: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(entry.title).font(.headline).lineLimit(2)
                HStack(spacing: 10) {
                    ProjectLabel(project: project,
                                 fallback: entry.projectId == nil ? .noProject : .unavailableProject)
                    if entry.billable {
                        Label(.historyBillable, systemImage: "banknote")
                    }
                }
                .font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 5) {
                if let end = entry.end {
                    Text(TrackedTime.clock(entry.elapsed(at: end)))
                } else {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Label(TrackedTime.clock(entry.elapsed(at: context.date)), systemImage: "timer")
                            .foregroundStyle(.tint)
                    }
                }
                HStack(spacing: 4) {
                    Text(entry.start, style: .time)
                    Text(verbatim: "–")
                    if let end = entry.end {
                        Text(end, style: .time)
                    } else {
                        Text(.historyRunning)
                    }
                }
                .font(.caption).foregroundStyle(.secondary)
            }
            .font(.headline).monospacedDigit()
            .fixedSize(horizontal: true, vertical: false)
        }
    }
}
