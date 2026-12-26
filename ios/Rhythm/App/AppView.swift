import SwiftUI
import ComposableArchitecture

struct AppView: View {
    @Bindable var store: StoreOf<AppFeature>
    @Environment(\.scenePhase) var scenePhase

    var body: some View {
        Group {
            if let onboardingStore = store.scope(state: \.onboarding, action: \.onboarding) {
                OnboardingView(store: onboardingStore)
            } else {
                mainTabs
            }
        }
        .task {
            store.send(.timer(.restore))
            if store.onboarding == nil { store.send(.settings(.onAppear)) }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.send(.appBecameActive)
                store.send(.timer(.reconcile))
            }
        }
        .alert(
            "Couldn't save",
            isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.send(.errorDismissed) } }
            ),
            presenting: store.errorMessage
        ) { _ in
            Button("Retry save") { store.send(.retrySave) }
            Button("Close", role: .cancel) { store.send(.errorDismissed) }
        } message: { message in
            Text("Your focus record is still pending. Retry to save it on this device.")
        }
    }

    private var mainTabs: some View {
        TabView {
            TodayView(store: store)
            .toolbar(store.timer.isRunning || store.timer.isPaused ? .hidden : .visible, for: .tabBar)
            .tabItem { Label("Today", systemImage: "house") }
            TimelineView(store: store.scope(state: \.timeline, action: \.timeline))
                .tabItem { Label("Cycles", systemImage: "clock.arrow.circlepath") }
            InsightsView(store: store.scope(state: \.timeline, action: \.timeline))
                .tabItem { Label("Insights", systemImage: "chart.bar") }
            SettingsView(store: store.scope(state: \.settings, action: \.settings))
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
        .tint(Color(red: 0.66, green: 0.22, blue: 0.13))
        .sheet(isPresented: Binding(
            get: { store.showRitual },
            set: { isPresented in if !isPresented { store.send(.ritualDismissed) } }
        )) {
            RitualView(store: store.scope(state: \.ritual, action: \.ritual), isSaving: store.isSaving, saveError: store.errorMessage)
                .interactiveDismissDisabled()
        }
        .sheet(isPresented: Binding(
            get: { store.paywall != nil },
            set: { isPresented in if !isPresented { store.send(.paywallDismissed) } }
        )) {
            if let paywallStore = store.scope(state: \.paywall, action: \.paywall) {
                PaywallView(store: paywallStore)
            }
        }
    }
}
