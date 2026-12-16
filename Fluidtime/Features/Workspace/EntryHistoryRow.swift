import SwiftUI

struct EntryHistoryRow: View {
    static let actionWidth: CGFloat = 68
    @State private var hovered = false
    @FocusState private var startFocused: Bool
    let project: Project?
    let actions: EntryActionMenu

    private var entry: TimeEntry { actions.entry }

    var body: some View {
        HStack(spacing: 0) {
            Button(action: actions.edit) {
                entryDetails
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!actions.canEdit)
            .help(.editEntry)
            .accessibilityValue(entry.billable ? .historyBillable : .historyNonBillable)
            .accessibilityHint(.editEntry)
            rowActions
                .frame(width: Self.actionWidth, alignment: .trailing)
                .disabled(actions.disablesActions)
        }
        .padding(.horizontal, 12)
        .contentShape(Rectangle())
        .contextMenu { actions }
        .onHover { hovered = $0 }
        .background {
            RoundedRectangle(cornerRadius: 7)
                .fill(Color.primary.opacity(hovered ? 0.045 : 0))
        }
    }

    private var startLabel: LocalizedStringResource {
        actions.hasActiveTimer ? .stopTheCurrentTimerAndStartANewTimerFor(entry.title) : .startANewTimerFor(entry.title)
    }

    private var rowActions: some View {
        HStack(spacing: 6) {
            Button(action: actions.start) {
                Image(systemName: "play.fill")
                    .foregroundStyle(hovered || startFocused ? Color.accentColor : .clear)
                    .frame(width: 26, height: 26)
                    .contentShape(Rectangle())
            }
            .focused($startFocused)
            .allowsHitTesting(hovered || startFocused)
            .help(startLabel)
            .accessibilityLabel(startLabel)
            actions.moreButton
        }
        .buttonStyle(.borderless)
    }

    private var entryDetails: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 5) {
                Text(entry.title).font(.body.weight(.medium)).lineLimit(2)
                projectName.font(.callout)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 5) {
                duration
                timeRange.font(.callout)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var projectName: some View {
        ProjectLabel(project: project, fallback: entry.projectId == nil ? .noProject : .unavailableProject)
            .foregroundStyle(.secondary).lineLimit(1)
    }

    private var timeRange: some View {
        HStack(spacing: 4) {
            Text(entry.start, style: .time)
            Text(verbatim: "–")
            if let end = entry.end {
                Text(end, style: .time)
            } else {
                Text(.historyRunning).foregroundStyle(.tint)
            }
        }
        .monospacedDigit().foregroundStyle(.secondary).fixedSize()
    }

    private var duration: some View {
        Group {
            if let end = entry.end {
                Text(TrackedTime.clock(entry.elapsed(at: end)))
            } else {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(TrackedTime.clock(entry.elapsed(at: context.date)))
                        .foregroundStyle(.tint)
                }
            }
        }
        .font(.headline.monospacedDigit()).fixedSize()
    }
}
