import SwiftData
import SwiftUI
import UIKit

struct CameraView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let roll: FilmRoll

    @StateObject private var camera = CameraCaptureModel()
    @State private var captureError: String?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            cameraSurface

            VStack {
                topBar

                Spacer()

                HStack(alignment: .center) {
                    CameraDial(title: "ISO", value: "400")
                    Spacer()

                    Button {
                        if camera.canUseCamera {
                            camera.capturePhoto { result in
                                switch result {
                                case .success(let image):
                                    saveCapturedFrame(image)
                                case .failure(let error):
                                    captureError = error.localizedDescription
                                }
                            }
                        } else {
                            saveGeneratedSimulatorFrame()
                        }
                    } label: {
                        Circle()
                            .fill(.white)
                            .frame(width: 74, height: 74)
                            .overlay {
                                Circle()
                                    .stroke(.black.opacity(0.85), lineWidth: 3)
                                    .frame(width: 60, height: 60)
                            }
                    }
                    .disabled(!roll.canShoot)
                    .opacity(roll.canShoot ? 1 : 0.35)
                    .accessibilityLabel("셔터")

                    Spacer()
                    CameraDial(title: "EV", value: "0")
                }
                .padding(.horizontal, 34)
                .padding(.bottom, 32)
            }
        }
        .alert("저장 실패", isPresented: .constant(captureError != nil)) {
            Button("확인") {
                captureError = nil
            }
        } message: {
            Text(captureError ?? "")
        }
        .task {
            camera.start()
        }
        .onDisappear {
            camera.stop()
        }
    }

    @ViewBuilder
    private var cameraSurface: some View {
        switch camera.state {
        case .ready:
            CameraPreview(session: camera.session)
                .filmLivePreview(style: previewStyle)
                .ignoresSafeArea()
                .overlay(alignment: .center) {
                    viewfinderFrame
                }
        case .configuring, .idle:
            fallbackSurface(message: "카메라 준비 중")
        case .unavailable(let message), .failed(let message):
            fallbackSurface(message: message)
        }
    }

    private var viewfinderFrame: some View {
        RoundedRectangle(cornerRadius: 2)
            .stroke(.white.opacity(0.42), lineWidth: 1)
            .frame(width: 230, height: 154)
    }

    private func fallbackSurface(message: String) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [.black, .gray.opacity(0.26), .black],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay {
                VStack(spacing: 14) {
                    viewfinderFrame

                    Text(message)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.68))
                }
            }
            .filmLivePreview(style: previewStyle)
            .ignoresSafeArea()
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("닫기")

            VStack(spacing: 3) {
                Text(FilmEffectProcessor.cameraLabel(for: roll))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.72))

                Text("\(roll.presentationBrandName) / \(roll.presentationStockName)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.88))
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)
            }
            .frame(maxWidth: .infinity)

            Text("\(roll.remainingFrames)")
                .font(.headline.monospacedDigit().weight(.semibold))
                .foregroundStyle(.white.opacity(0.88))
                .frame(width: 44, height: 44)
                .accessibilityLabel("남은 컷 \(roll.remainingFrames)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .renderRollGlass(in: Capsule(), tint: .white.opacity(0.04), interactive: true)
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }

    private var previewStyle: FilmPreviewStyle {
        FilmEffectProcessor.previewStyle(for: roll)
    }

    private func saveCapturedFrame(_ image: UIImage) {
        do {
            let frameIndex = roll.framesUsed + 1
            let renderedImage = FilmEffectProcessor.render(image, for: roll)
            let fileName = try PhotoFileStore().save(renderedImage, rollID: roll.id, frameIndex: frameIndex)
            let photo = FilmPhoto(frameIndex: frameIndex, fileName: fileName, roll: roll)
            roll.photos.append(photo)
            modelContext.insert(photo)

            if roll.shouldStartDevelopmentAfterCapture() {
                roll.startDevelopment()
                NotificationManager.scheduleDevelopmentComplete(for: roll)
            }

            try modelContext.save()
            dismiss()
        } catch {
            captureError = error.localizedDescription
        }
    }

    private func saveGeneratedSimulatorFrame() {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 1200, height: 1600))
        let image = renderer.image { context in
            let cgContext = context.cgContext
            let hue = CGFloat.random(in: 0...1)
            UIColor(hue: hue, saturation: 0.42, brightness: 0.78, alpha: 1).setFill()
            cgContext.fill(CGRect(x: 0, y: 0, width: 1200, height: 1600))

            UIColor.white.withAlphaComponent(0.18).setFill()
            for index in 0..<8 {
                let y = CGFloat(index) * 190 + CGFloat.random(in: -20...35)
                cgContext.fill(CGRect(x: 0, y: y, width: 1200, height: 80))
            }

            let text = "\(roll.presentationDisplayName)\nFrame \(roll.framesUsed + 1)"
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 64, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            text.draw(in: CGRect(x: 90, y: 1120, width: 980, height: 250), withAttributes: attributes)
        }
        saveCapturedFrame(image)
    }
}

private struct CameraDial: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.white.opacity(0.58))
            Text(value)
                .font(.headline.monospacedDigit().weight(.semibold))
                .foregroundStyle(.white.opacity(0.88))
        }
        .frame(width: 58)
    }
}

private extension View {
    func filmLivePreview(style: FilmPreviewStyle) -> some View {
        modifier(FilmLivePreviewModifier(style: style))
    }
}

private struct FilmLivePreviewModifier: ViewModifier {
    let style: FilmPreviewStyle

    func body(content: Content) -> some View {
        content
            .saturation(style.saturation)
            .contrast(style.contrast)
            .brightness(style.brightness)
            .overlay {
                Color(uiColor: style.washColor)
                    .opacity(style.washOpacity)
                    .blendMode(style.isMonochrome ? .softLight : .overlay)
            }
            .overlay {
                if style.leakOpacity > 0 {
                    LiveHalationOverlay(opacity: style.leakOpacity)
                }
            }
            .overlay {
                LiveVignetteOverlay(opacity: style.vignetteOpacity)
            }
            .overlay {
                LiveFilmGrainOverlay(opacity: style.grainOpacity)
            }
            .compositingGroup()
    }
}

private struct LiveHalationOverlay: View {
    let opacity: CGFloat

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    Color(red: 1, green: 0.16, blue: 0.08).opacity(opacity),
                    Color(red: 1, green: 0.55, blue: 0.12).opacity(opacity * 0.34),
                    .clear
                ],
                center: .topTrailing,
                startRadius: 6,
                endRadius: 360
            )

            LinearGradient(
                colors: [
                    Color(red: 0.2, green: 0.09, blue: 0.68).opacity(opacity * 0.42),
                    .clear
                ],
                startPoint: .bottomLeading,
                endPoint: .center
            )
        }
        .blendMode(.screen)
        .allowsHitTesting(false)
    }
}

private struct LiveVignetteOverlay: View {
    let opacity: CGFloat

    var body: some View {
        RadialGradient(
            colors: [
                .clear,
                .clear,
                .black.opacity(opacity)
            ],
            center: .center,
            startRadius: 40,
            endRadius: 420
        )
        .blendMode(.multiply)
        .allowsHitTesting(false)
    }
}

private struct LiveFilmGrainOverlay: View {
    let opacity: CGFloat

    var body: some View {
        Canvas { context, size in
            guard opacity > 0 else { return }

            let step: CGFloat = 7
            var y: CGFloat = 0
            while y < size.height {
                var x: CGFloat = 0
                while x < size.width {
                    let seed = abs(sin((x + 13) * 12.9898 + (y + 7) * 78.233))
                    let alpha = opacity * (0.18 + seed * 0.7)
                    let white = 0.34 + seed * 0.58
                    context.fill(
                        Path(CGRect(x: x, y: y, width: 1.1, height: 1.1)),
                        with: .color(Color(white: white).opacity(alpha))
                    )
                    x += step
                }
                y += step
            }
        }
        .blendMode(.softLight)
        .allowsHitTesting(false)
    }
}
