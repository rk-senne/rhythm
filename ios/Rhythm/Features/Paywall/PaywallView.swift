import SwiftUI
import ComposableArchitecture

struct PaywallView: View {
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
                Text("Unlock the full experience")
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(.top, 40)

            // Features
            VStack(alignment: .leading, spacing: 12) {
                Text("Premium membership").font(.headline)
                ProFeatureRow(icon: "brain", text: "AI weekly summaries")
                ProFeatureRow(icon: "calendar", text: "Calendar write-back")
                
            }
            .padding()

            Spacer()

            // Packages
            ForEach(store.packages) { pkg in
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

            Button("Restore Purchases") { store.send(.restoreTapped) }
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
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
