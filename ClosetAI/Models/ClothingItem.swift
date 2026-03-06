import Foundation

enum ClothingCategory: String, Codable, CaseIterable {
    case tops = "Tops"
    case bottoms = "Bottoms"
    case dresses = "Dresses"
    case outerwear = "Outerwear"
    case shoes = "Shoes"
    case accessories = "Accessories"
    case other = "Other"

    var icon: String {
        switch self {
        case .tops: return "tshirt"
        case .bottoms: return "figure.stand"
        case .dresses: return "figure.dress.line.vertical.figure"
        case .outerwear: return "cloud.snow"
        case .shoes: return "shoeprints.fill"
        case .accessories: return "bag"
        case .other: return "questionmark.circle"
        }
    }
}

struct ClothingItem: Identifiable, Codable, Equatable {
    let id: UUID
    var imagePath: String
    var category: ClothingCategory
    var colors: [String]
    var patterns: [String]
    var dateAdded: Date
    var wearCount: Int
    var isArchived: Bool
    var notes: String?

    init(
        id: UUID = UUID(),
        imagePath: String,
        category: ClothingCategory = .other,
        colors: [String] = [],
        patterns: [String] = [],
        dateAdded: Date = Date(),
        wearCount: Int = 0,
        isArchived: Bool = false,
        notes: String? = nil
    ) {
        self.id = id
        self.imagePath = imagePath
        self.category = category
        self.colors = colors
        self.patterns = patterns
        self.dateAdded = dateAdded
        self.wearCount = wearCount
        self.isArchived = isArchived
        self.notes = notes
    }

    static func == (lhs: ClothingItem, rhs: ClothingItem) -> Bool {
        lhs.id == rhs.id
    }
}
