import SwiftUI

/// Original procedural artwork; no animation assets or third-party runtime.
struct BreathingBloom: View {
    let expansion: CGFloat
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) * 0.40
            for strand in 0..<36 {
                let angle = CGFloat(strand) * .pi / 18
                var path = Path()
                path.move(to: center)
                for step in 1...32 {
                    let t = CGFloat(step) / 32
                    let r = radius * t
                    let wave = sin(t * .pi * 2 + angle * 3) * 0.22
                    path.addLine(to: CGPoint(x: center.x + cos(angle + wave) * r,
                                             y: center.y + sin(angle + wave) * r))
                }
                context.stroke(path, with: .color(Color.white.opacity(0.22 + Double(strand % 3) * 0.09)), lineWidth: 0.9)
            }
            let glow = CGRect(x: center.x - 20, y: center.y - 20, width: 40, height: 40)
            context.fill(Path(ellipseIn: glow), with: .radialGradient(Gradient(colors: [.white.opacity(0.9), .white.opacity(0)]), center: center, startRadius: 1, endRadius: 20))
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 250)
        .scaleEffect(expansion)
        .accessibilityHidden(true)
    }
}
