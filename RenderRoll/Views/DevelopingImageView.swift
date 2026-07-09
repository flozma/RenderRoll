import SwiftUI

struct DevelopingImageView: View {
    let photo: FilmPhoto
    let progress: Double

    private let fileStore = PhotoFileStore()

    var body: some View {
        ZStack {
            if let uiImage = fileStore.image(for: photo) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .blur(radius: blurRadius)
                    .saturation(saturation)
                    .contrast(contrast)
                    .overlay {
                        MosaicOverlay(progress: progress)
                            .blendMode(.hardLight)
                    }
            } else {
                Rectangle()
                    .fill(.gray.opacity(0.22))
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.white.opacity(0.5))
                    }
            }

            VStack {
                HStack {
                    Text("#\(photo.frameIndex)")
                    Spacer()
                    Text(progressText)
                }
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(.white.opacity(0.82))
                .padding(10)

                Spacer()
            }
        }
        .clipped()
        .background(.black)
    }

    private var blurRadius: CGFloat {
        CGFloat((1 - progress) * 28)
    }

    private var saturation: Double {
        0.25 + progress * 0.85
    }

    private var contrast: Double {
        0.75 + progress * 0.35
    }

    private var progressText: String {
        progress >= 1 ? "READY" : "\(Int(progress * 100))%"
    }
}

private struct MosaicOverlay: View {
    let progress: Double

    var body: some View {
        Canvas { context, size in
            let clamped = min(max(progress, 0), 1)
            let block = max(7, 42 - clamped * 35)
            let opacity = max(0, 0.78 - clamped * 0.78)

            var y: CGFloat = 0
            while y < size.height {
                var x: CGFloat = 0
                while x < size.width {
                    let seed = Int((x + y * 17).rounded()) % 9
                    let shade = Double(seed) / 9.0
                    let color = Color.white.opacity(opacity * (0.18 + shade * 0.44))
                    context.fill(
                        Path(CGRect(x: x, y: y, width: block + 1, height: block + 1)),
                        with: .color(color)
                    )
                    x += block
                }
                y += block
            }
        }
        .allowsHitTesting(false)
    }
}
