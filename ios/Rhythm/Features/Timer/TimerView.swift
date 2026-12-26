import SwiftUI
import ComposableArchitecture
import AVFoundation

struct TimerView: View {
    let store: StoreOf<TimerFeature>
    var onStart: () -> Void = {}
    @StateObject private var sound = SoundscapePlayer()
    @AppStorage("rhythm.quietMode") private var quietMode = false
    @AppStorage("rhythm.ambientVolume") private var volume = 0.2
    @State private var confirmEnd = false

    var body: some View {
        NavigationStack {
            ZStack {
                RhythmBackdrop(stage: .ember)
                ScrollView {
                    VStack(spacing: 24) {
                        Text("R H Y T H M").font(.caption).tracking(3)
                        Text(store.isPaused ? "Focus paused" : "One thing at a time.")
                            .font(.system(.largeTitle, design: .serif))
                            .multilineTextAlignment(.center)
                        ZStack {
                            Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1)
                                .frame(width: 230, height: 230).accessibilityHidden(true)
                            if quietMode {
                                Image(systemName: "moon").font(.system(size: 48))
                                    .accessibilityLabel("Countdown hidden")
                            } else {
                                Text(Duration.seconds(store.secondsRemaining).formatted(.time(pattern: .minuteSecond)))
                                    .font(.system(size: 56, weight: .thin, design: .monospaced))
                                    .accessibilityLabel("\(store.secondsRemaining / 60) minutes, \(store.secondsRemaining % 60) seconds remaining")
                            }
                        }
                        Button(quietMode ? "Show countdown" : "Hide countdown") { quietMode.toggle() }
                            .frame(minHeight: 44)
                        Button(store.isPaused ? "Resume focus" : "Pause focus") {
                            store.send(store.isPaused ? .resumeTapped : .pauseTapped)
                        }.buttonStyle(RhythmPill())
                        VStack(alignment: .leading, spacing: 12) {
                            Picker("Soundscape", selection: Binding(
                                get: { sound.selection },
                                set: { sound.choose($0, volume: volume) }
                            )) {
                                ForEach(RhythmSound.allCases) { option in
                                    Text(option.title).tag(option)
                                }
                            }.tint(.white)
                            Slider(value: $volume, in: 0...1)
                                .accessibilityLabel("Ambient volume")
                                .disabled(sound.selection == .silence)
                            if let error = sound.error { Text(error).font(.caption) }
                        }.padding(16).background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 20))
                        Button("End focus", role: .destructive) { confirmEnd = true }
                            .foregroundStyle(.white).frame(minHeight: 44)
                    }.padding(24).frame(maxWidth: 520).frame(maxWidth: .infinity)
                }.foregroundStyle(.white)
            }.toolbar(.hidden, for: .navigationBar)
        }
        .alert("End this focus session?", isPresented: $confirmEnd) {
            Button("Keep focusing", role: .cancel) {}
            Button("End focus", role: .destructive) { store.send(.stopTapped) }
        } message: { Text("Time already spent focusing can be saved in your cycle.") }
        .onChange(of: volume) { _, value in sound.setVolume(value) }
        .onDisappear { sound.stop() }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in sound.stop() }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)) { note in
            if let reason = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
               reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue { sound.stop() }
        }
    }
}
