import SwiftUI
import ComposableArchitecture

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    let store: StoreOf<PaywallFeature>

    var body: some View {
        ZStack {
            RhythmBackdrop(stage: .solstice)
            ScrollView {
            VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "moon")
                    .font(.system(size: 48))
                    .foregroundStyle(.yellow)
                Text("Rhythm Pro")
                    .font(.system(.title, design: .serif))
                Text("Explore Rhythm Pro")
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(.top, 40)

            // Features
            VStack(alignment: .leading, spacing: 12) {
                Text("Premium membership").font(.headline)
                Text("Core focus and recovery remain free.")
                
            }
            .padding()

            Spacer()

            if store.packages.isEmpty && !store.isPro {
                Text("No plans available right now.")
                Button("Refresh plans") { store.send(.onAppear) }
            }
            if let message = store.message { Text(message).font(.subheadline) }
            if store.isPurchasing { ProgressView("Please wait") }
            // Packages
            ForEach(store.packages.filter { !$0.period.isEmpty }) { pkg in
                Button {
                    store.send(.purchaseTapped(pkg.id))
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(pkg.period)
                                .font(.headline)
                            Text(pkg.title)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        Spacer()
                        Text(pkg.price)
                            .font(.headline)
                    }
                    .padding()
                    .background(.white.opacity(0.12))
                    .cornerRadius(12)
                }
                .disabled(store.isPurchasing)
            }

            Text("Subscriptions renew automatically unless cancelled. Manage or cancel in your Apple Account settings. Review the price and terms before confirming.")
                .font(.caption)
            Button("Restore purchases") { store.send(.restoreTapped) }
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
                .disabled(store.isPurchasing)
            Button("Continue without Pro") { dismiss() }
        }
        .padding()
            .foregroundStyle(.white)
            }
        }
        .onAppear { store.send(.onAppear) }
    }
}

struct ProFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.white)
                .frame(width: 24)
            Text(text)
        }
    }
}
