import ComposableArchitecture

@Reducer
struct HistoryEditorsFeature {
    @ObservableState
    struct State: Equatable {
        var editors: IdentifiedArrayOf<EntryEditorFeature.State> = []
    }

    enum Action: Equatable {
        case editors(IdentifiedActionOf<EntryEditorFeature>)
    }

    var body: some ReducerOf<Self> {
        EmptyReducer()
            .forEach(\.editors, action: \.editors) { EntryEditorFeature() }
    }
}
