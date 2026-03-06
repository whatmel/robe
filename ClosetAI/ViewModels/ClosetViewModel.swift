import Foundation
import Combine
import UIKit

class ClosetViewModel: ObservableObject {
    @Published var clothingItems: [ClothingItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedCategory: ClothingCategory?

    var filteredItems: [ClothingItem] {
        var items = clothingItems

        if let category = selectedCategory {
            items = items.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            items = items.filter {
                $0.category.rawValue.lowercased().contains(searchText.lowercased()) ||
                $0.colors.contains { $0.lowercased().contains(searchText.lowercased()) }
            }
        }

        return items.sorted { $0.dateAdded > $1.dateAdded }
    }

    func loadItems() {
        isLoading = true
        errorMessage = nil

        do {
            clothingItems = try DatabaseService.shared.getAllClothingItems()
        } catch {
            errorMessage = "Failed to load items: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func addItem(from image: UIImage, category: ClothingCategory = .other, colors: [String] = [], patterns: [String] = [], completion: @escaping (ClothingItem?) -> Void) {
        let itemId = UUID()

        guard let savedPath = ImageService.shared.saveImage(image, withId: itemId) else {
            completion(nil)
            return
        }

        let existingItems = clothingItems.filter { $0.category == category }

        VisionService.shared.findSimilarItems(newImage: image, existingItems: existingItems) { [weak self] similarItem in
            if let similar = similarItem {
                var updatedItem = similar
                updatedItem.wearCount += 1

                do {
                    try DatabaseService.shared.updateClothingItem(updatedItem)
                    self?.loadItems()
                    completion(updatedItem)
                } catch {
                    print("Error updating similar item: \(error)")
                }
            } else {
                let newItem = ClothingItem(
                    id: itemId,
                    imagePath: savedPath,
                    category: category,
                    colors: colors,
                    patterns: patterns,
                    dateAdded: Date(),
                    wearCount: 1
                )

                do {
                    try DatabaseService.shared.insertClothingItem(newItem)
                    self?.loadItems()
                    completion(newItem)
                } catch {
                    print("Error inserting new item: \(error)")
                    completion(nil)
                }
            }
        }
    }

    func updateItem(_ item: ClothingItem) {
        do {
            try DatabaseService.shared.updateClothingItem(item)
            loadItems()
        } catch {
            errorMessage = "Failed to update item: \(error.localizedDescription)"
        }
    }

    func deleteItem(_ item: ClothingItem) {
        do {
            ImageService.shared.deleteImage(atPath: item.imagePath)
            try DatabaseService.shared.deleteClothingItem(item.id)
            loadItems()
        } catch {
            errorMessage = "Failed to delete item: \(error.localizedDescription)"
        }
    }

    func getItem(byId id: UUID) -> ClothingItem? {
        return clothingItems.first { $0.id == id }
    }

    func incrementWearCount(for item: ClothingItem) {
        var updatedItem = item
        updatedItem.wearCount += 1
        updateItem(updatedItem)

        let record = WearRecord(itemId: item.id, date: Date())
        try? DatabaseService.shared.insertWearRecord(record)
    }
}
