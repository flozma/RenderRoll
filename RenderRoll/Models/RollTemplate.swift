import Foundation
import SwiftUI

struct RollTemplate: Identifiable, Hashable {
    let id = UUID()
    let brandName: String
    let stockName: String
    let maxFrames: Int
    let colorHex: String
    let accentHex: String

    var displayName: String {
        "\(brandName) \(stockName)"
    }

    var prefersDarkLabel: Bool {
        switch colorHex.uppercased() {
        case "F1B51C", "E6B57A", "D7D7D7":
            true
        default:
            false
        }
    }

    static let catalog: [RollTemplate] = [
        .init(brandName: "Forest", stockName: "400", maxFrames: 36, colorHex: "14735B", accentHex: "E24134"),
        .init(brandName: "Sunny Gold", stockName: "200", maxFrames: 24, colorHex: "F1B51C", accentHex: "C52923"),
        .init(brandName: "Portrait", stockName: "160", maxFrames: 24, colorHex: "E6B57A", accentHex: "3F6E8C"),
        .init(brandName: "Mono", stockName: "400", maxFrames: 12, colorHex: "1F1F1F", accentHex: "D7D7D7"),
        .init(brandName: "Night", stockName: "800", maxFrames: 36, colorHex: "433066", accentHex: "EF4D56")
    ]
}

extension FilmRoll {
    private var presentationTemplate: RollTemplate? {
        RollTemplate.catalog.first {
            $0.colorHex.caseInsensitiveCompare(colorHex) == .orderedSame
                && $0.maxFrames == maxFrames
        } ?? RollTemplate.catalog.first {
            $0.stockName == stockName && $0.maxFrames == maxFrames
        }
    }

    var presentationBrandName: String {
        presentationTemplate?.brandName ?? brandName
    }

    var presentationStockName: String {
        presentationTemplate?.stockName ?? stockName
    }

    var presentationDisplayName: String {
        "\(presentationBrandName) \(presentationStockName)"
    }

    var prefersDarkLabel: Bool {
        switch colorHex.uppercased() {
        case "F1B51C", "E6B57A", "D7D7D7":
            true
        default:
            false
        }
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue)
    }
}
