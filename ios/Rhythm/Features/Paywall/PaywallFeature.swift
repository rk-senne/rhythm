import ComposableArchitecture

@Reducer
struct PaywallFeature {
    @ObservableState
    struct State: Equatable {
        var isPro: Bool = false
        var packages: [PackageInfo] = []
        var isPurchasing: Bool = false
        var message: String?
    }

    enum Action {
        case onAppear
        case proStatusChecked(Bool)
        case packagesLoaded([PackageInfo])
        case purchaseTapped(String)
        case purchaseResult(Bool)
        case restoreTapped
        case restoreResult(Bool)
        case operationFailed
    }

    @Dependency(\.paywallClient) var paywallClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.message = nil
                return .run { send in
                    let isPro = await paywallClient.checkProStatus()
                    await send(.proStatusChecked(isPro))
                    if !isPro {
                        let packages = try await paywallClient.getOfferings()
                        await send(.packagesLoaded(packages))
                    }
                } catch: { _, send in await send(.operationFailed) }
            case let .proStatusChecked(isPro):
                state.isPro = isPro
                return .none
            case let .packagesLoaded(packages):
                state.packages = packages
                return .none
            case let .purchaseTapped(id):
                guard !state.isPurchasing else { return .none }
                state.message = nil
                state.isPurchasing = true
                return .run { send in
                    let success = try await paywallClient.purchase(id)
                    await send(.purchaseResult(success))
                } catch: { _, send in await send(.operationFailed) }
            case let .purchaseResult(success):
                state.isPurchasing = false
                state.isPro = success
                if !success { state.message = "Purchase not completed. You can try again." }
                return .none
            case .restoreTapped:
                guard !state.isPurchasing else { return .none }
                state.isPurchasing = true
                state.message = nil
                return .run { send in
                    let success = try await paywallClient.restore()
                    await send(.restoreResult(success))
                } catch: { _, send in await send(.operationFailed) }
            case let .restoreResult(success):
                state.isPurchasing = false
                state.isPro = success
                if !success { state.message = "No active Pro subscription was found." }
                return .none
            case .operationFailed:
                state.isPurchasing = false
                state.message = "We couldn’t complete that request. Try again when you’re connected."
                return .none
            }
        }
    }
}
