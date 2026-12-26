import SwiftUI
import ComposableArchitecture

struct SettingsView: View {
    @Bindable var store: StoreOf<SettingsFeature>

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "moon").font(.title)
                        Text("Your preferences").font(.system(.title, design: .serif))
                        Text("A rhythm that fits your day.").foregroundStyle(.secondary)
                    }.padding(.vertical, 12)
                }
                Section("Focus") {
                    Picker("Duration", selection: $store.focusDurationMinutes) {
                        Text("25 min").tag(25)
                        Text("45 min").tag(45)
                        Text("60 min").tag(60)
                        Text("90 min").tag(90)
                        Text("120 min").tag(120)
                    }
                    Text("Soundscapes and countdown visibility can be changed during focus.").font(.caption)
                }
                Section("Hydration") {
                    Stepper("Goal: \(store.dailyHydrationGoalMl) ml", value: $store.dailyHydrationGoalMl, in: 500...5000, step: 250)
                }
                Section("Privacy") {
                    Text("Focus and recovery records are stored locally in this version.")
                }
            }
            .navigationTitle("Profile")
            .tint(Color(red: 0.66, green: 0.22, blue: 0.13))
            .onAppear { store.send(.onAppear) }
        }
    }
}
