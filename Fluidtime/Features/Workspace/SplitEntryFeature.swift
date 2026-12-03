import ComposableArchitecture
import Foundation

@Reducer
struct SplitEntryFeature {
    @ObservableState
    struct State: Equatable {
        let entry: TimeEntry
        let range: ClosedRange<Date>
        var point: Date

        init?(entry: TimeEntry) {
            guard let end = entry.end else { return nil }
            let first = Date(timeIntervalSince1970: floor(entry.start.timeIntervalSince1970) + 1)
            let last = Date(timeIntervalSince1970: ceil(end.timeIntervalSince1970) - 1)
            guard first <= last else { return nil }
            self.entry = entry
            range = first ... last
            let middle = floor((first.timeIntervalSince1970 + last.timeIntervalSince1970) / 2)
            let minute = Date(timeIntervalSince1970: floor(middle / 60) * 60)
            point = range.contains(minute) ? minute : Date(timeIntervalSince1970: middle)
        }
    }

    enum Action: ViewAction, Equatable { case view(View) }
    enum View: BindableAction, Equatable {
        case binding(BindingAction<State>)
        case cancel
        case confirm
    }

    @Dependency(\.dismiss) var dismiss
    var body: some ReducerOf<Self> {
        BindingReducer(action: \.view)
        Reduce { _, action in
            if case .view(.cancel) = action {
                return .run { _ in await dismiss() }
            }
            return .none
        }
    }
}
