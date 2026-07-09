import SwiftUI

struct RollCardView: View {
    let roll: FilmRoll

    var body: some View {
        VStack(spacing: 7) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: roll.colorHex))
                    .shadow(color: .black.opacity(0.32), radius: 8, x: 0, y: 6)

                VStack(spacing: 5) {
                    Capsule()
                        .fill(Color(hex: roll.accentHex))
                        .frame(height: 10)

                    Text(roll.presentationBrandName)
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(labelColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)

                    Text(roll.presentationStockName)
                        .font(.system(size: 8, weight: .semibold, design: .rounded))
                        .foregroundStyle(labelColor.opacity(0.86))
                        .lineLimit(2)
                        .minimumScaleFactor(0.55)
                        .multilineTextAlignment(.center)

                    Spacer(minLength: 2)

                    HStack(spacing: 2) {
                        ForEach(0..<min(roll.maxFrames, 12), id: \.self) { index in
                            Circle()
                                .fill(index < min(roll.framesUsed, 12) ? labelColor : labelColor.opacity(0.22))
                                .frame(width: 3.5, height: 3.5)
                        }
                    }
                }
                .padding(8)
            }
            .aspectRatio(0.68, contentMode: .fit)

            Text(statusText)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.white.opacity(0.66))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }

    private var labelColor: Color {
        roll.prefersDarkLabel ? .black.opacity(0.78) : .white
    }

    private var statusText: String {
        switch roll.status {
        case .shooting:
            "\(roll.framesUsed)/\(roll.maxFrames)"
        case .developing:
            "\(Int(roll.developmentProgress * 100))%"
        case .developed:
            "Ready"
        }
    }
}
