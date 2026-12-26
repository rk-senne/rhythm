import ComposableArchitecture

@Reducer
struct RitualFeature {
    enum Step: String, Equatable { case breathe, hydrate, journal, complete }

    @ObservableState
    struct State: Equatable {
        var currentStep: Step = .breathe
        var hydrated: Bool = false
        var didBreathe = false
        var journalText: String = ""
        var mood: Mood?
        var draftSaveFailed = false
    }

    enum Action {
        case nextStep
        case breathingCompleted
        case skipRecovery
        case hydrateToggled
        case journalTextChanged(String)
        case moodSelected(Mood?)
        case completed
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .breathingCompleted:
                state.didBreathe = true
                return .none
            case .skipRecovery:
                state.currentStep = .complete
                return .none
            case .nextStep:
                switch state.currentStep {
                case .breathe: state.currentStep = .hydrate
                case .hydrate: state.currentStep = .journal
                case .journal: state.currentStep = .complete
                case .complete: return .send(.completed)
                }
                return .none
            case .hydrateToggled:
                state.hydrated.toggle()
                return .none
            case let .journalTextChanged(text):
                state.journalText = text
                return .none
            case let .moodSelected(mood):
                state.mood = mood
                return .none
            case .completed:
                return .none
            }
        }
    }
}
