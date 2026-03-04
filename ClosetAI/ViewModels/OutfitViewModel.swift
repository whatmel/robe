import Foundation
import Combine
import UIKit

class OutfitViewModel: ObservableObject {
    @Published var outfits: [Outfit] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadOutfits() {
        isLoading = true
        errorMessage = nil

        do {
            outfits = try DatabaseService.shared.getAllOutfits()
        } catch {
            errorMessage = "Failed to load outfits: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func addOutfit(from image: UIImage, itemIds: [UUID], notes: String? = nil, completion: @escaping (Outfit?) -> Void) {
        let outfitId = UUID()

        guard let savedPath = ImageService.shared.saveImage(image, withId: outfitId) else {
            completion(nil)
            return
        }

        let newOutfit = Outfit(
            id: outfitId,
            imagePath: savedPath,
            itemIds: itemIds,
            date: Date(),
            notes: notes,
            isFavorite: false
        )

        do {
            try DatabaseService.shared.insertOutfit(newOutfit)

            for itemId in itemIds {
                if var item = try? DatabaseService.shared.getClothingItem(byId: itemId) {
                    item.wearCount += 1
                    try? DatabaseService.shared.updateClothingItem(item)

                    let record = WearRecord(itemId: itemId, date: Date(), outfitId: outfitId)
                    try? DatabaseService.shared.insertWearRecord(record)
                }
            }

            loadOutfits()
            completion(newOutfit)
        } catch {
            print("Error inserting outfit: \(error)")
            completion(nil)
        }
    }

    func toggleFavorite(_ outfit: Outfit) {
        var updatedOutfit = outfit
        updatedOutfit.isFavorite.toggle()

        do {
            try DatabaseService.shared.updateOutfit(updatedOutfit)
            loadOutfits()
        } catch {
            errorMessage = "Failed to update outfit: \(error.localizedDescription)"
        }
    }

    func deleteOutfit(_ outfit: Outfit) {
        do {
            ImageService.shared.deleteImage(atPath: outfit.imagePath)
            try DatabaseService.shared.deleteOutfit(outfit.id)
            loadOutfits()
        } catch {
            errorMessage = "Failed to delete outfit: \(error.localizedDescription)"
        }
    }

    func getOutfitsForItem(_ itemId: UUID) -> [Outfit] {
        return outfits.filter { $0.itemIds.contains(itemId) }
    }
}
