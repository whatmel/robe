import Foundation
import UIKit

class ImageService {
    static let shared = ImageService()

    private let fileManager = FileManager.default

    private var imagesDirectory: URL {
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imagesPath = documentsPath.appendingPathComponent("Images", isDirectory: true)

        if !fileManager.fileExists(atPath: imagesPath.path) {
            try? fileManager.createDirectory(at: imagesPath, withIntermediateDirectories: true)
        }

        return imagesPath
    }

    private init() {}

    func saveImage(_ image: UIImage, withId id: UUID) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }

        let filename = "\(id.uuidString).jpg"
        let filePath = imagesDirectory.appendingPathComponent(filename)

        do {
            try data.write(to: filePath)
            return filename
        } catch {
            print("Error saving image: \(error)")
            return nil
        }
    }

    func loadImage(fromPath path: String) -> UIImage? {
        let filePath = imagesDirectory.appendingPathComponent(path)
        return UIImage(contentsOfFile: filePath.path)
    }

    func deleteImage(atPath path: String) {
        let filePath = imagesDirectory.appendingPathComponent(path)
        try? fileManager.removeItem(at: filePath)
    }

    func imageExists(atPath path: String) -> Bool {
        let filePath = imagesDirectory.appendingPathComponent(path)
        return fileManager.fileExists(atPath: filePath.path)
    }

    func getFullPath(for filename: String) -> URL {
        return imagesDirectory.appendingPathComponent(filename)
    }

    func resizeImage(_ image: UIImage, toMaxDimension maxDimension: CGFloat) -> UIImage {
        let size = image.size

        if size.width <= maxDimension && size.height <= maxDimension {
            return image
        }

        let ratio = size.width / size.height
        var newSize: CGSize

        if ratio > 1 {
            newSize = CGSize(width: maxDimension, height: maxDimension / ratio)
        } else {
            newSize = CGSize(width: maxDimension * ratio, height: maxDimension)
        }

        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return resizedImage ?? image
    }
}
