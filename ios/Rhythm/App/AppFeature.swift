import ComposableArchitecture
import Foundation

@Reducer
struct AppFeature {
    @ObservableState
    struct State: Equatable {
        var timer = TimerFeature.State()
        var ritual = RitualFeature.State()
        var timeline = TimelineFeature.State()
        var settings = SettingsFeature.State()
        var showRitual: Bool = false
        var currentCycleId: UUID?
        // Non-nil => show first-run onboarding instead of the main app.
        var onboarding: OnboardingFeature.State?
        // Monetization / gating.
        var isPro: Bool = false
        var cyclesCompletedToday: Int = 0
        var hasSeenPaywall: Bool = false
        var paywall: PaywallFeature.State?
        var errorMessage: String?
        var isSaving = false
    }

    enum Action {
        case timer(TimerFeature.Action)
        case ritual(RitualFeature.Action)
        case timeline(TimelineFeature.Action)
        case settings(SettingsFeature.Action)
        case onboarding(OnboardingFeature.Action)
        case cycleSaved
        case appBecameActive
        case syncCompleted
        case ritualDismissed
        case startCycleRequested
        case prepareCycle(minutes: Int)
        case entitlementsLoaded(isPro: Bool)
        case paywall(PaywallFeature.Action)
        case paywallDismissed
        case saveFailed(String)
        case errorDismissed
        case retrySave
    }

    @Dependency(\.dataClient) var dataClient
    @Dependency(\.recoveryDraftClient) var draftClient
    @Dependency(\.syncClient) var syncClient
    @Dependency(\.keychainClient) var keychainClient
    @Dependency(\.healthKitClient) var healthKitClient
    @Dependency(\.authClient) var authClient
    @Dependency(\.paywallClient) var paywallClient
    @Dependency(\.telemetry) var telemetry

    var body: some ReducerOf<Self> {
        Scope(state: \.timer, action: \.timer) { TimerFeature() }
        Scope(state: \.ritual, action: \.ritual) { RitualFeature() }
        Scope(state: \.timeline, action: \.timeline) { TimelineFeature() }
        Scope(state: \.settings, action: \.settings) { SettingsFeature() }

        // Run the onboarding child before the core reducer, so that when the
        // core clears onboarding on completion the child has already handled the
        // action (avoids "action sent to nil child" runtime warnings).
        EmptyReducer()
            .ifLet(\.onboarding, action: \.onboarding) {
                OnboardingFeature()
            }

        EmptyReducer()
            .ifLet(\.paywall, action: \.paywall) {
                PaywallFeature()
            }

        Reduce { state, action in
            switch action {
            case .timer(.timerFinished):
                guard let session = state.timer.session, session.phase == .finished,
                      !state.showRitual, !state.isSaving else { return .none }
                state.showRitual = true
                state.currentCycleId = session.id
                if let draft = draftClient.load(), draft.sessionID == session.id {
                    state.ritual.currentStep = RitualFeature.Step(rawValue: draft.step) ?? .breathe
                    state.ritual.hydrated = draft.hydrated
                    state.ritual.didBreathe = draft.didBreathe
                    state.ritual.journalText = draft.journal
                    state.ritual.mood = draft.mood.flatMap(Mood.init(rawValue:))
                }
                return .none

            case .ritual(.completed), .retrySave:
                guard let snapshot = state.timer.session, snapshot.phase == .finished,
                      !state.isSaving else { return .none }
                state.isSaving = true
                state.errorMessage = nil
                let journal = state.ritual.journalText
                let hydrated = state.ritual.hydrated
                let mood = state.ritual.mood
                let recovery = state.ritual.didBreathe || hydrated || !journal.isEmpty || mood != nil
                return .run { send in
                    try await dataClient.saveFocusRecord(snapshot, recovery, journal, mood, hydrated)
                    await send(.cycleSaved)
                } catch: { error, send in
                    await send(.saveFailed(error.localizedDescription))
                }

            case .ritual:
                guard let id = state.currentCycleId else { return .none }
                let draft = RecoveryDraft(sessionID: id, step: state.ritual.currentStep.rawValue, hydrated: state.ritual.hydrated, didBreathe: state.ritual.didBreathe, journal: state.ritual.journalText, mood: state.ritual.mood?.rawValue)
                do { try draftClient.save(draft); state.ritual.draftSaveFailed = false }
                catch { state.ritual.draftSaveFailed = true }
                return .none

            case .cycleSaved:
                try? draftClient.save(nil)
                state.isSaving = false
                state.showRitual = false
                state.currentCycleId = nil
                state.ritual = RitualFeature.State()

                return .merge(
                    .send(.timer(.clearSavedSession)),
                    .send(.timeline(.onAppear)),
                    .run { _ in telemetry.track(.cycleCompleted) }
                )

            case .appBecameActive:
                // V1 is local-first; no purchase SDK or network sync at launch.
                return .merge(.send(.timeline(.onAppear)), .send(.settings(.onAppear)))

            case .syncCompleted:
                return .send(.timeline(.onAppear))

            case .ritualDismissed:
                state.showRitual = false
                return .none

            case let .onboarding(.completed(focusDuration)):
                // Apply the user's chosen cycle length and finish onboarding.
                state.timer.focusDuration = focusDuration * 60
                state.settings.focusDurationMinutes = focusDuration
                state.onboarding = nil
                return .merge(.send(.settings(.save)), .run { _ in
                    OnboardingStatus.markComplete()
                    telemetry.track(.onboardingCompleted)
                })

            case .onboarding:
                return .none

            case .settings(.binding), .settings(.loaded):
                if state.timer.session == nil {
                    state.timer.focusDuration = state.settings.focusDurationMinutes * 60
                }
                return .none

            case let .prepareCycle(minutes):
                guard state.timer.session == nil, (5...120).contains(minutes) else { return .none }
                state.timer.focusDuration = minutes * 60
                state.settings.focusDurationMinutes = minutes
                return .merge(.send(.settings(.save)), .send(.startCycleRequested))

            case .startCycleRequested:
                guard state.timer.session == nil, !state.isSaving else { return .none }
                return .send(.timer(.startTapped))

            case let .entitlementsLoaded(isPro):
                state.isPro = isPro
                return .none

            case let .timeline(.loaded(items, _, _)):
                state.cyclesCompletedToday = items.count
                return .none

            case .paywall(.purchaseResult(true)), .paywall(.restoreResult(true)):
                state.isPro = true
                state.paywall = nil
                return .none

            case .paywall:
                return .none

            case .paywallDismissed:
                state.paywall = nil
                return .none

            case let .saveFailed(message):
                state.isSaving = false
                state.errorMessage = message
                return .none

            case .errorDismissed:
                state.errorMessage = nil
                return .none

            default:
                return .none
            }
        }
    }
}
