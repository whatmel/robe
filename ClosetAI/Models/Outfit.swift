import Foundation

struct Outfit: Identifiable, Codable, Equatable {
    let id: UUID
    var imagePath: String
    var itemIds: [UUID]
    var date: Date
    var notes: String?
    var isFavorite: Bool

    init(
        id: UUID = UUID(),
        imagePath: String,
        itemIds: [UUID] = [],
        date: Date = Date(),
        notes: String? = nil,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.imagePath = imagePath
        self.itemIds = itemIds
        self.date = date
        self.notes = notes
        self.isFavorite = isFavorite
    }

    static func == (lhs: Outfit, rhs: Outfit) -> Bool {
        lhs.id == rhs.id
    }
}
