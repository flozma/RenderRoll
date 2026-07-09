import Foundation
import SwiftData

enum DevelopmentPolicy: String, Codable, CaseIterable, Identifiable {
    case afterFullRoll
    case afterTwentyFourHours

    var id: String { rawValue }

    var title: String {
        switch self {
        case .afterFullRoll:
            "롤을 모두 찍으면 현상"
        case .afterTwentyFourHours:
            "24시간 뒤 확인"
        }
    }
}

enum RollStatus: String {
    case shooting
    case developing
    case developed
}

@Model
final class FilmRoll {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var brandName: String
    var stockName: String
    var maxFrames: Int
    var colorHex: String
    var accentHex: String
    var createdAt: Date
    var developmentPolicyRawValue: String
    var developmentStartedAt: Date?
    var developmentCompletedAt: Date?

    @Relationship(deleteRule: .cascade, inverse: \FilmPhoto.roll)
    var photos: [FilmPhoto]

    init(
        id: UUID = UUID(),
        displayName: String,
        brandName: String,
        stockName: String,
        maxFrames: Int,
        colorHex: String,
        accentHex: String,
        developmentPolicy: DevelopmentPolicy = .afterTwentyFourHours,
        createdAt: Date = .now
    ) {
        self.id = id
        self.displayName = displayName
        self.brandName = brandName
        self.stockName = stockName
        self.maxFrames = maxFrames
        self.colorHex = colorHex
        self.accentHex = accentHex
        self.createdAt = createdAt
        self.developmentPolicyRawValue = developmentPolicy.rawValue
        self.photos = []
    }

    var developmentPolicy: DevelopmentPolicy {
        get { DevelopmentPolicy(rawValue: developmentPolicyRawValue) ?? .afterTwentyFourHours }
        set { developmentPolicyRawValue = newValue.rawValue }
    }

    var sortedPhotos: [FilmPhoto] {
        photos.sorted { $0.frameIndex < $1.frameIndex }
    }

    var framesUsed: Int {
        photos.count
    }

    var remainingFrames: Int {
        max(maxFrames - framesUsed, 0)
    }

    var isFull: Bool {
        framesUsed >= maxFrames
    }

    var status: RollStatus {
        if let completedAt = developmentCompletedAt, completedAt <= .now {
            return .developed
        }

        if developmentStartedAt != nil {
            return .developing
        }

        return .shooting
    }

    var canShoot: Bool {
        status != .developed && remainingFrames > 0
    }

    var developmentProgress: Double {
        guard let start = developmentStartedAt, let complete = developmentCompletedAt else {
            return status == .developed ? 1 : 0
        }

        let total = complete.timeIntervalSince(start)
        guard total > 0 else { return 1 }

        let step: TimeInterval = 5 * 60
        let elapsed = max(Date.now.timeIntervalSince(start), 0)
        let steppedElapsed = floor(elapsed / step) * step
        return min(max(steppedElapsed / total, 0), 1)
    }

    var readyAt: Date? {
        developmentCompletedAt
    }

    func shouldStartDevelopmentAfterCapture() -> Bool {
        switch developmentPolicy {
        case .afterFullRoll:
            return isFull
        case .afterTwentyFourHours:
            return photos.count == 1
        }
    }

    func startDevelopment(duration: TimeInterval = 24 * 60 * 60) {
        guard developmentStartedAt == nil else { return }
        let start = Date.now
        developmentStartedAt = start
        developmentCompletedAt = start.addingTimeInterval(duration)
    }
}

@Model
final class FilmPhoto {
    @Attribute(.unique) var id: UUID
    var frameIndex: Int
    var fileName: String
    var capturedAt: Date
    var roll: FilmRoll?

    init(
        id: UUID = UUID(),
        frameIndex: Int,
        fileName: String,
        capturedAt: Date = .now,
        roll: FilmRoll? = nil
    ) {
        self.id = id
        self.frameIndex = frameIndex
        self.fileName = fileName
        self.capturedAt = capturedAt
        self.roll = roll
    }
}
