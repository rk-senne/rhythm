import SwiftUI
import CoreTransferable
import UniformTypeIdentifiers
import UIKit

struct RhythmMomentImage: Transferable {
    let png: Data
    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { $0.png }
            .suggestedFileName("Rhythm-Moment")
    }
}

struct RhythmArtwork: View {
    let stage: Int
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) * 0.41
            for i in 0..<max(8, stage * 8) {
                let angle = CGFloat(i) * 2 * .pi / CGFloat(max(8, stage * 8))
                var path = Path()
                path.move(to: center)
                path.addQuadCurve(to: CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius),
                                  control: CGPoint(x: center.x + sin(angle) * radius * 0.82, y: center.y - cos(angle) * radius * 0.82))
                context.stroke(path, with: .color(Color(red: 0.77, green: 0.64, blue: 0.42)), lineWidth: 1.3)
            }
        }.accessibilityHidden(true)
    }
}

struct RhythmMomentView: View {
    let progress: LivingRhythm
    @Environment(\.dismiss) private var dismiss
    @State private var includeStats = false
    @State private var image: UIImage?
    @State private var png: Data?

    private var artwork: some View {
        VStack(spacing: 22) {
            Image(systemName: "moon.fill").font(.title2).foregroundStyle(Color(red: 0.77, green: 0.64, blue: 0.42))
            Text("R H Y T H M").font(.caption).tracking(4)
            Text("Time well spent.").font(.system(size: 34, design: .serif)).multilineTextAlignment(.center)
            RhythmArtwork(stage: progress.stageIndex).frame(height: 200)
            if includeStats {
                Text(progress.stage).font(.system(.title2, design: .serif))
                Text("\(progress.focusedDays.count) focus days").font(.subheadline)
            }
            Text("Progress, not perfection.").font(.system(.body, design: .serif).italic())
        }
        .padding(32)
        .frame(width: 340, height: 500)
        .foregroundStyle(Color(red: 0.97, green: 0.94, blue: 0.89))
        .background(Color(red: 0.13, green: 0.11, blue: 0.10))
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    ViewThatFits(in: .horizontal) {
                        artwork
                        artwork.scaleEffect(0.8).frame(width: 272, height: 400)
                    }
                    Toggle("Include focus days and milestone", isOn: $includeStats)
                    Text("No journal text or personal identifiers are included.").font(.caption).foregroundStyle(.secondary)
                    if let png, let image {
                        ShareLink(item: RhythmMomentImage(png: png), preview: SharePreview("Rhythm moment", image: Image(uiImage: image))) {
                            Label("Share artwork", systemImage: "square.and.arrow.up")
                        }.buttonStyle(.borderedProminent)
                    } else { Text("Artwork unavailable. Try changing the preview.").font(.caption) }
                }.padding()
            }.navigationTitle("Rhythm moment")
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
        .task(id: includeStats) {
            let renderer = ImageRenderer(content: artwork.environment(\.dynamicTypeSize, .medium))
            renderer.scale = 3
            image = renderer.uiImage
            png = image?.pngData()
        }
    }
}
