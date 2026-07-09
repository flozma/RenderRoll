import CoreImage
import UIKit

struct FilmPreviewStyle {
    let saturation: Double
    let contrast: Double
    let brightness: Double
    let washColor: UIColor
    let washOpacity: CGFloat
    let vignetteOpacity: CGFloat
    let grainOpacity: CGFloat
    let leakOpacity: CGFloat
    let isMonochrome: Bool
}

struct FilmEffectProcessor {
    private static let context = CIContext(options: [.workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB) as Any])

    static func render(_ image: UIImage, for roll: FilmRoll) -> UIImage {
        let profile = FilmEffectProfile(roll: roll)
        let normalized = image.normalizedForRendering()

        guard var ciImage = CIImage(image: normalized) else {
            return image
        }

        let extent = ciImage.extent

        if profile.isMonochrome {
            ciImage = ciImage.applyingFilter("CIPhotoEffectNoir")
        } else {
            ciImage = ciImage.applyingFilter(
                "CITemperatureAndTint",
                parameters: [
                    "inputNeutral": CIVector(x: 6500, y: 0),
                    "inputTargetNeutral": CIVector(x: profile.temperature, y: profile.tint)
                ]
            )
        }

        ciImage = ciImage.applyingFilter(
            "CIExposureAdjust",
            parameters: ["inputEV": profile.exposure]
        )

        ciImage = ciImage.applyingFilter(
            "CIHighlightShadowAdjust",
            parameters: [
                "inputHighlightAmount": profile.highlightAmount,
                "inputShadowAmount": profile.shadowAmount
            ]
        )

        ciImage = ciImage.applyingFilter(
            "CIColorControls",
            parameters: [
                kCIInputSaturationKey: profile.saturation,
                kCIInputContrastKey: profile.contrast,
                kCIInputBrightnessKey: profile.brightness
            ]
        )

        if profile.bloomIntensity > 0 {
            ciImage = ciImage.applyingFilter(
                "CIBloom",
                parameters: [
                    kCIInputIntensityKey: profile.bloomIntensity,
                    kCIInputRadiusKey: profile.bloomRadius
                ]
            )
        }

        ciImage = ciImage.applyingFilter(
            "CIVignette",
            parameters: [
                kCIInputIntensityKey: profile.vignetteIntensity,
                kCIInputRadiusKey: profile.vignetteRadius
            ]
        )

        guard let cgImage = context.createCGImage(ciImage.cropped(to: extent), from: extent) else {
            return image
        }

        let rendered = UIImage(cgImage: cgImage, scale: normalized.scale, orientation: .up)
        return rendered.addingFilmOverlays(profile: profile)
    }

    static func cameraLabel(for roll: FilmRoll) -> String {
        FilmEffectProfile(roll: roll).cameraLabel
    }

    static func previewStyle(for roll: FilmRoll) -> FilmPreviewStyle {
        FilmEffectProfile(roll: roll).previewStyle
    }
}

private struct FilmEffectProfile {
    let cameraLabel: String
    let saturation: Double
    let contrast: Double
    let brightness: Double
    let exposure: Double
    let highlightAmount: Double
    let shadowAmount: Double
    let temperature: Double
    let tint: Double
    let vignetteIntensity: Double
    let vignetteRadius: Double
    let bloomIntensity: Double
    let bloomRadius: Double
    let grainOpacity: CGFloat
    let washColor: UIColor
    let washOpacity: CGFloat
    let leakOpacity: CGFloat
    let isMonochrome: Bool

    private init(
        cameraLabel: String,
        saturation: Double,
        contrast: Double,
        brightness: Double,
        exposure: Double,
        highlightAmount: Double,
        shadowAmount: Double,
        temperature: Double,
        tint: Double,
        vignetteIntensity: Double,
        vignetteRadius: Double,
        bloomIntensity: Double,
        bloomRadius: Double,
        grainOpacity: CGFloat,
        washColor: UIColor,
        washOpacity: CGFloat,
        leakOpacity: CGFloat,
        isMonochrome: Bool
    ) {
        self.cameraLabel = cameraLabel
        self.saturation = saturation
        self.contrast = contrast
        self.brightness = brightness
        self.exposure = exposure
        self.highlightAmount = highlightAmount
        self.shadowAmount = shadowAmount
        self.temperature = temperature
        self.tint = tint
        self.vignetteIntensity = vignetteIntensity
        self.vignetteRadius = vignetteRadius
        self.bloomIntensity = bloomIntensity
        self.bloomRadius = bloomRadius
        self.grainOpacity = grainOpacity
        self.washColor = washColor
        self.washOpacity = washOpacity
        self.leakOpacity = leakOpacity
        self.isMonochrome = isMonochrome
    }

    init(roll: FilmRoll) {
        switch roll.colorHex.uppercased() {
        case "14735B":
            self.init(
                cameraLabel: "SUPERIA NEG",
                saturation: 1.18,
                contrast: 1.05,
                brightness: 0.006,
                exposure: 0.04,
                highlightAmount: 0.82,
                shadowAmount: 0.42,
                temperature: 7100,
                tint: -10,
                vignetteIntensity: 0.28,
                vignetteRadius: 1.8,
                bloomIntensity: 0.04,
                bloomRadius: 2.5,
                grainOpacity: 0.068,
                washColor: UIColor(red: 0.03, green: 0.34, blue: 0.29, alpha: 1),
                washOpacity: 0.1,
                leakOpacity: 0.02,
                isMonochrome: false
            )
        case "F1B51C":
            self.init(
                cameraLabel: "GOLD CHROME",
                saturation: 1.14,
                contrast: 1.08,
                brightness: 0.018,
                exposure: 0.2,
                highlightAmount: 0.68,
                shadowAmount: 0.3,
                temperature: 7800,
                tint: 14,
                vignetteIntensity: 0.22,
                vignetteRadius: 1.95,
                bloomIntensity: 0.05,
                bloomRadius: 3.5,
                grainOpacity: 0.066,
                washColor: UIColor(red: 0.98, green: 0.63, blue: 0.11, alpha: 1),
                washOpacity: 0.18,
                leakOpacity: 0.05,
                isMonochrome: false
            )
        case "E6B57A":
            self.init(
                cameraLabel: "PORTRA SOFT",
                saturation: 0.98,
                contrast: 0.94,
                brightness: 0.026,
                exposure: 0.16,
                highlightAmount: 0.62,
                shadowAmount: 0.54,
                temperature: 7350,
                tint: 10,
                vignetteIntensity: 0.16,
                vignetteRadius: 2.15,
                bloomIntensity: 0.035,
                bloomRadius: 3.0,
                grainOpacity: 0.038,
                washColor: UIColor(red: 0.96, green: 0.62, blue: 0.46, alpha: 1),
                washOpacity: 0.11,
                leakOpacity: 0.018,
                isMonochrome: false
            )
        case "1F1F1F":
            self.init(
                cameraLabel: "HP5 MONO",
                saturation: 0,
                contrast: 1.16,
                brightness: -0.01,
                exposure: -0.03,
                highlightAmount: 0.62,
                shadowAmount: 0.28,
                temperature: 6500,
                tint: 0,
                vignetteIntensity: 0.46,
                vignetteRadius: 1.5,
                bloomIntensity: 0,
                bloomRadius: 0,
                grainOpacity: 0.105,
                washColor: UIColor(white: 0.72, alpha: 1),
                washOpacity: 0.035,
                leakOpacity: 0,
                isMonochrome: true
            )
        case "433066":
            self.init(
                cameraLabel: "800T HALATION",
                saturation: 1.22,
                contrast: 1.2,
                brightness: -0.012,
                exposure: 0.02,
                highlightAmount: 0.58,
                shadowAmount: 0.24,
                temperature: 4300,
                tint: 28,
                vignetteIntensity: 0.48,
                vignetteRadius: 1.42,
                bloomIntensity: 0.5,
                bloomRadius: 12,
                grainOpacity: 0.118,
                washColor: UIColor(red: 0.32, green: 0.2, blue: 0.76, alpha: 1),
                washOpacity: 0.2,
                leakOpacity: 0.18,
                isMonochrome: false
            )
        default:
            self.init(
                cameraLabel: "FILM RENDER",
                saturation: 1.02,
                contrast: 1.08,
                brightness: 0,
                exposure: 0,
                highlightAmount: 0.76,
                shadowAmount: 0.3,
                temperature: 6600,
                tint: 0,
                vignetteIntensity: 0.28,
                vignetteRadius: 1.8,
                bloomIntensity: 0.04,
                bloomRadius: 3,
                grainOpacity: 0.05,
                washColor: UIColor(white: 0.88, alpha: 1),
                washOpacity: 0.08,
                leakOpacity: 0.02,
                isMonochrome: false
            )
        }
    }

    var previewStyle: FilmPreviewStyle {
        FilmPreviewStyle(
            saturation: isMonochrome ? 0 : saturation,
            contrast: contrast,
            brightness: brightness + exposure * 0.08,
            washColor: washColor,
            washOpacity: min(washOpacity * 0.88, 0.2),
            vignetteOpacity: min(CGFloat(vignetteIntensity) * 0.38, 0.22),
            grainOpacity: min(grainOpacity * 0.82, 0.1),
            leakOpacity: min(leakOpacity * 0.9, 0.16),
            isMonochrome: isMonochrome
        )
    }
}

private extension UIImage {
    func normalizedForRendering() -> UIImage {
        guard imageOrientation != .up else { return self }

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false

        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }

    func addingFilmOverlays(profile: FilmEffectProfile) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true

        return UIGraphicsImageRenderer(size: size, format: format).image { rendererContext in
            let rect = CGRect(origin: .zero, size: size)
            draw(in: rect)

            let context = rendererContext.cgContext

            context.setBlendMode(profile.isMonochrome ? .softLight : .overlay)
            profile.washColor.withAlphaComponent(profile.washOpacity).setFill()
            context.fill(rect)

            if profile.leakOpacity > 0 {
                drawLightLeak(in: context, rect: rect, opacity: profile.leakOpacity)
            }

            drawGrain(in: context, rect: rect, opacity: profile.grainOpacity)
        }
    }

    func drawLightLeak(in context: CGContext, rect: CGRect, opacity: CGFloat) {
        context.saveGState()
        context.setBlendMode(.screen)

        let colors = [
            UIColor(red: 1, green: 0.18, blue: 0.11, alpha: opacity).cgColor,
            UIColor(red: 1, green: 0.58, blue: 0.1, alpha: opacity * 0.34).cgColor,
            UIColor.clear.cgColor
        ] as CFArray

        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 0.34, 1]) else {
            context.restoreGState()
            return
        }

        let start = CGPoint(x: rect.maxX * 0.92, y: rect.minY + rect.height * 0.08)
        let radius = max(rect.width, rect.height) * 0.54
        context.drawRadialGradient(gradient, startCenter: start, startRadius: 0, endCenter: start, endRadius: radius, options: [.drawsAfterEndLocation])
        context.restoreGState()
    }

    func drawGrain(in context: CGContext, rect: CGRect, opacity: CGFloat) {
        guard opacity > 0 else { return }

        context.saveGState()
        context.setBlendMode(.softLight)

        let area = rect.width * rect.height
        let speckCount = Int(min(max(area / 1500, 2400), 8500))
        let maxSize = max(0.8, min(rect.width, rect.height) / 520)

        for _ in 0..<speckCount {
            let white = CGFloat.random(in: 0.35...1)
            let alpha = opacity * CGFloat.random(in: 0.18...0.8)
            UIColor(white: white, alpha: alpha).setFill()

            let size = CGFloat.random(in: 0.55...maxSize)
            let x = CGFloat.random(in: rect.minX...rect.maxX)
            let y = CGFloat.random(in: rect.minY...rect.maxY)
            context.fill(CGRect(x: x, y: y, width: size, height: size))
        }

        context.restoreGState()
    }
}
