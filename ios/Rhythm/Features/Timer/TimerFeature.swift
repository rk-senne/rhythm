import ComposableArchitecture
import Foundation

@Reducer
struct TimerFeature {
    @ObservableState
    struct State: Equatable {
        var secondsRemaining = 0
        var focusDuration = 5400
        var session: FocusSessionSnapshot?
        var isRunning: Bool { session?.phase == .running }
        var isPaused: Bool { session?.phase == .paused }
        var startedAt: Date? { session?.startedAt }
    }

    enum Action {
        case startTapped, stopTapped, pauseTapped, resumeTapped
        case timerTick(Int), timerFinished, restore, reconcile, clearSavedSession
    }

    @Dependency(\.timerClient) var timerClient
    @Dependency(\.focusSessionClient) var persistence
    @Dependency(\.notificationClient) var notificationClient
    @Dependency(\.date.now) var now
    private enum CancelID { case timer }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .startTapped:
                guard state.session == nil else { return .none }
                state.session = FocusSessionSnapshot(now: now, duration: state.focusDuration)
                state.secondsRemaining = state.focusDuration
                persistence.save(state.session)
                return run(state.secondsRemaining)
            case .pauseTapped:
                guard state.isRunning else { return .none }
                state.session?.pause(at: now)
                state.secondsRemaining = state.session?.remainingSeconds ?? 0
                persistence.save(state.session)
                return .merge(.cancel(id: CancelID.timer), cancelReminder())
            case .resumeTapped:
                guard state.isPaused else { return .none }
                if state.secondsRemaining == 0 { return .send(.stopTapped) }
                state.session?.resume(at: now)
                persistence.save(state.session)
                return run(state.secondsRemaining)
            case .stopTapped:
                guard state.isRunning || state.isPaused else { return .none }
                state.session?.finish(at: now, early: true)
                state.secondsRemaining = state.session?.remainingSeconds ?? 0
                if state.session?.elapsedSeconds == 0 {
                    state.session = nil
                    persistence.save(nil)
                    return .merge(.cancel(id: CancelID.timer), cancelReminder())
                }
                persistence.save(state.session)
                return .merge(.cancel(id: CancelID.timer), cancelReminder(), .send(.timerFinished))
            case let .timerTick(remaining):
                guard state.isRunning else { return .none }
                state.secondsRemaining = min(state.secondsRemaining, max(0, remaining))
                state.session?.remainingSeconds = state.secondsRemaining
                if state.secondsRemaining == 0 {
                    state.session?.finish(at: now, early: false)
                    persistence.save(state.session)
                    return .merge(.cancel(id: CancelID.timer), cancelReminder(), .send(.timerFinished))
                }
                return .none
            case .restore:
                guard state.session == nil, let snapshot = persistence.load() else { return .none }
                state.session = snapshot
                state.focusDuration = snapshot.plannedSeconds
                state.secondsRemaining = snapshot.remaining(at: now)
                state.session?.remainingSeconds = state.secondsRemaining
                if snapshot.phase == .finished { return .send(.timerFinished) }
                if snapshot.phase == .paused { return .none }
                if state.secondsRemaining == 0 { return .send(.timerTick(0)) }
                return run(state.secondsRemaining)
            case .reconcile:
                guard state.isRunning, let snapshot = state.session else { return .none }
                let remaining = snapshot.remaining(at: now)
                if remaining == 0 { return .send(.timerTick(0)) }
                state.secondsRemaining = min(state.secondsRemaining, remaining)
                state.session?.remainingSeconds = state.secondsRemaining
                persistence.save(state.session)
                return run(state.secondsRemaining)
            case .timerFinished:
                return .none
            case .clearSavedSession:
                state.session = nil
                state.secondsRemaining = 0
                persistence.save(nil)
                return .merge(.cancel(id: CancelID.timer), cancelReminder())
            }
        }
    }

    private func run(_ remaining: Int) -> Effect<Action> {
        .run { send in
            try? await notificationClient.scheduleRitualReminder(Date().addingTimeInterval(TimeInterval(remaining)))
            guard !Task.isCancelled else { return }
            for await value in await timerClient.start(remaining) {
                guard !Task.isCancelled else { return }
                await send(.timerTick(value))
            }
        }.cancellable(id: CancelID.timer, cancelInFlight: true)
    }

    private func cancelReminder() -> Effect<Action> {
        .run { _ in await notificationClient.cancelRitualReminder() }
    }
}
