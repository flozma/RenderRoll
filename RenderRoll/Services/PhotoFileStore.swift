import UIKit

struct PhotoFileStore {
    enum StoreError: Error {
        case invalidImageData
    }

    private let folderName = "FilmFrames"

    var framesDirectory: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appending(path: folderName, directoryHint: .isDirectory)
    }

    func save(_ image: UIImage, rollID: UUID, frameIndex: Int) throws -> String {
        try FileManager.default.createDirectory(at: framesDirectory, withIntermediateDirectories: true)
        let fileName = "\(rollID.uuidString)-\(String(format: "%03d", frameIndex)).jpg"
        let fileURL = framesDirectory.appending(path: fileName)

        guard let data = image.jpegData(compressionQuality: 0.92) else {
            throw StoreError.invalidImageData
        }

        try data.write(to: fileURL, options: [.atomic])
        return fileName
    }

    func imageURL(for fileName: String) -> URL {
        framesDirectory.appending(path: fileName)
    }

    func image(for photo: FilmPhoto) -> UIImage? {
        UIImage(contentsOfFile: imageURL(for: photo.fileName).path)
    }

    func delete(fileNames: [String]) throws {
        for fileName in fileNames {
            let url = imageURL(for: fileName)
            if FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.removeItem(at: url)
            }
        }
    }
}
