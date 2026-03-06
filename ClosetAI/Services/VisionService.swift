import Foundation
import Vision
import UIKit

class VisionService {
    static let shared = VisionService()

    private init() {}

    func detectClothingItems(in image: UIImage, completion: @escaping ([CGRect]) -> Void) {
        guard let cgImage = image.cgImage else {
            completion([])
            return
        }

        let request = VNDetectRectanglesRequest { request, error in
            guard error == nil,
                  let results = request.results as? [VNRectangleObservation] else {
                completion([])
                return
            }

            let rectangles = results.map { $0.boundingBox }
            completion(rectangles)
        }

        request.minimumAspectRatio = 0.3
        request.maximumAspectRatio = 1.0
        request.minimumSize = 0.1
        request.maximumObservations = 10

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("Vision detection error: \(error)")
                completion([])
            }
        }
    }

    func generateFeaturePrint(for image: UIImage, completion: @escaping (VNFeaturePrintObservation?) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }

        let request = VNGenerateImageFeaturePrintRequest()

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])

                if let result = request.results?.first as? VNFeaturePrintObservation {
                    completion(result)
                } else {
                    completion(nil)
                }
            } catch {
                print("Feature print generation error: \(error)")
                completion(nil)
            }
        }
    }

    func compareFeaturePrints(
        _ print1: VNFeaturePrintObservation,
        _ print2: VNFeaturePrintObservation
    ) -> Bool {
        var distance: Float = 0

        do {
            try print1.computeDistance(&distance, to: print2)
            return distance < 15.0
        } catch {
            print("Feature print comparison error: \(error)")
            return false
        }
    }

    func findSimilarItems(
        newImage: UIImage,
        existingItems: [ClothingItem],
        completion: @escaping (ClothingItem?) -> Void
    ) {
        guard !existingItems.isEmpty else {
            completion(nil)
            return
        }

        generateFeaturePrint(for: newImage) { [weak self] newPrint in
            guard let newPrint = newPrint else {
                completion(nil)
                return
            }

            let dispatchGroup = DispatchGroup()
            var similarItem: ClothingItem?

            for item in existingItems {
                dispatchGroup.enter()

                if let existingImage = ImageService.shared.loadImage(fromPath: item.imagePath) {
                    self?.generateFeaturePrint(for: existingImage) { existingPrint in
                        defer { dispatchGroup.leave() }

                        guard let existingPrint = existingPrint else { return }

                        if self?.compareFeaturePrints(newPrint, existingPrint) == true {
                            similarItem = item
                        }
                    }
                } else {
                    dispatchGroup.leave()
                }
            }

            dispatchGroup.notify(queue: .main) {
                completion(similarItem)
            }
        }
    }

    func detectDominantColors(in image: UIImage, completion: @escaping ([String]) -> Void) {
        guard let cgImage = image.cgImage else {
            completion([])
            return
        }

        let width = 50
        let height = 50

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            completion([])
            return
        }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        guard let data = context.data else {
            completion([])
            return
        }

        let pixelData = data.bindMemory(to: UInt8.self, capacity: width * height * 4)

        var colorCounts: [String: Int] = [:]

        for y in stride(from: 0, to: height, by: 5) {
            for x in stride(from: 0, to: width, by: 5) {
                let offset = (y * width + x) * 4
                let r = Int(pixelData[offset])
                let g = Int(pixelData[offset + 1])
                let b = Int(pixelData[offset + 2])

                let colorName = self.classifyColor(r: r, g: g, b: b)
                colorCounts[colorName, default: 0] += 1
            }
        }

        let sortedColors = colorCounts.sorted { $0.value > $1.value }
        let topColors = Array(sortedColors.prefix(5).map { $0.key })

        completion(topColors)
    }

    private func classifyColor(r: Int, g: Int, b: Int) -> String {
        let brightness = (r + g + b) / 3

        if brightness < 60 { return "Black" }
        if brightness > 200 { return "White" }

        let rG = r > g ? 1 : 0
        let rB = r > b ? 1 : 0
        let gB = g > b ? 1 : 0

        if rG == 1 && rB == 1 { return "Red" }
        if rG == 0 && rB == 0 { return "Blue" }
        if gB == 1 { return "Green" }
        if rG == 1 && gB == 0 { return "Yellow" }
        if rB == 1 { return "Purple" }
        if rG == 1 && rB == 1 && g < 100 { return "Orange" }

        return "Neutral"
    }
}
