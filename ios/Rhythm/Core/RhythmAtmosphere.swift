import SwiftUI
import UIKit

enum RhythmAtmosphere: String {
    case ember, porcelain, eucalyptus, stillwater, dusk, solstice
    var colors: [Color] {
        switch self {
        case .ember: [Color(red: 0.22, green: 0.07, blue: 0.05), Color(red: 0.66, green: 0.22, blue: 0.13)]
        case .porcelain: [Color(red: 0.28, green: 0.21, blue: 0.16), Color(red: 0.57, green: 0.43, blue: 0.32)]
        case .eucalyptus: [Color(red: 0.10, green: 0.22, blue: 0.19), Color(red: 0.32, green: 0.48, blue: 0.39)]
        case .stillwater: [Color(red: 0.08, green: 0.20, blue: 0.27), Color(red: 0.29, green: 0.43, blue: 0.49)]
        case .dusk: [Color(red: 0.23, green: 0.14, blue: 0.26), Color(red: 0.47, green: 0.32, blue: 0.45)]
        case .solstice: [Color(red: 0.29, green: 0.18, blue: 0.08), Color(red: 0.56, green: 0.39, blue: 0.19)]
        }
    }
}
struct RhythmBackdrop: View {
    var stage: RhythmAtmosphere
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: stage.colors, startPoint: .bottomLeading, endPoint: .topTrailing)
                if let photo = UIImage(named: "rhythm-" + stage.rawValue) {
                    Image(uiImage: photo).resizable().scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height).clipped()
                        .overlay(.black.opacity(0.34))
                }
                Canvas { context, size in
                    for index in 0..<18 {
                        let i = CGFloat(index)
                        var path = Path()
                        path.move(to: CGPoint(x: -size.width * 0.2, y: size.height * (0.1 + i * 0.035)))
                        path.addCurve(to: CGPoint(x: size.width * 1.2, y: size.height * (0.55 + i * 0.025)), control1: CGPoint(x: size.width * 0.75, y: -size.height * 0.2 + i * 13), control2: CGPoint(x: size.width * 0.1, y: size.height * 0.95 + i * 8))
                        context.stroke(path, with: .color(.white.opacity(0.045)), lineWidth: 1.5)
                    }
                }
                LinearGradient(colors: [.black.opacity(0.35), .clear, .black.opacity(0.45)], startPoint: .top, endPoint: .bottom)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
struct RhythmPill: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color(red: 0.20, green: 0.10, blue: 0.07))
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .frame(minHeight: 44)
            .background(Color(red: 0.98, green: 0.95, blue: 0.90), in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
