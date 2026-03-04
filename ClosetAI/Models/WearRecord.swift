import Foundation

struct WearRecord: Identifiable, Codable {
    let id: UUID
    let itemId: UUID
    let date: Date
    let outfitId: UUID?

    init(
        id: UUID = UUID(),
        itemId: UUID,
        date: Date = Date(),
        outfitId: UUID? = nil
    ) {
        self.id = id
        self.itemId = itemId
        self.date = date
        self.outfitId = outfitId
    }
}
