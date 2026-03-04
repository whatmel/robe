import Foundation
import SQLite

class DatabaseService {
    static let shared = DatabaseService()

    private var db: Connection?

    // Tables
    private let clothingItems = Table("clothing_items")
    private let outfits = Table("outfits")
    private let wearRecords = Table("wear_records")

    // Clothing Items Columns
    private let id = Expression<String>("id")
    private let imagePath = Expression<String>("image_path")
    private let category = Expression<String>("category")
    private let colors = Expression<String>("colors")
    private let patterns = Expression<String>("patterns")
    private let dateAdded = Expression<Date>("date_added")
    private let wearCount = Expression<Int>("wear_count")
    private let isArchived = Expression<Bool>("is_archived")
    private let notes = Expression<String?>("notes")

    // Outfits Columns
    private let itemIds = Expression<String>("item_ids")
    private let date = Expression<Date>("date")
    private let isFavorite = Expression<Bool>("is_favorite")

    // Wear Records Columns
    private let itemId = Expression<String>("item_id")
    private let outfitId = Expression<String?>("outfit_id")

    private init() {
        setupDatabase()
    }

    private func setupDatabase() {
        do {
            let path = NSSearchPathForDirectoriesInDomains(
                .documentDirectory, .userDomainMask, true
            ).first!

            db = try Connection("\(path)/closetai.sqlite3")

            try createTables()
        } catch {
            print("Database setup error: \(error)")
        }
    }

    private func createTables() throws {
        try db?.run(clothingItems.create(ifNotExists: true) { t in
            t.column(id, primaryKey: true)
            t.column(imagePath)
            t.column(category)
            t.column(colors)
            t.column(patterns)
            t.column(dateAdded)
            t.column(wearCount)
            t.column(isArchived)
            t.column(notes)
        })

        try db?.run(outfits.create(ifNotExists: true) { t in
            t.column(id, primaryKey: true)
            t.column(imagePath)
            t.column(itemIds)
            t.column(date)
            t.column(notes)
            t.column(isFavorite)
        })

        try db?.run(wearRecords.create(ifNotExists: true) { t in
            t.column(id, primaryKey: true)
            t.column(itemId)
            t.column(date)
            t.column(outfitId)
        })
    }

    // MARK: - Clothing Items

    func insertClothingItem(_ item: ClothingItem) throws {
        let colorsJson = try JSONEncoder().encode(item.colors)
        let patternsJson = try JSONEncoder().encode(item.patterns)

        let insert = clothingItems.insert(
            id <- item.id.uuidString,
            imagePath <- item.imagePath,
            category <- item.category.rawValue,
            colors <- String(data: colorsJson, encoding: .utf8) ?? "[]",
            patterns <- String(data: patternsJson, encoding: .utf8) ?? "[]",
            dateAdded <- item.dateAdded,
            wearCount <- item.wearCount,
            isArchived <- item.isArchived,
            notes <- item.notes
        )

        try db?.run(insert)
    }

    func getAllClothingItems() throws -> [ClothingItem] {
        guard let db = db else { return [] }

        var items: [ClothingItem] = []

        for row in try db.prepare(clothingItems.filter(isArchived == false)) {
            let colorsData = row[colors].data(using: .utf8) ?? Data()
            let patternsData = row[patterns].data(using: .utf8) ?? Data()

            let colorsArray = (try? JSONDecoder().decode([String].self, from: colorsData)) ?? []
            let patternsArray = (try? JSONDecoder().decode([String].self, from: patternsData)) ?? []

            let item = ClothingItem(
                id: UUID(uuidString: row[id]) ?? UUID(),
                imagePath: row[imagePath],
                category: ClothingCategory(rawValue: row[category]) ?? .other,
                colors: colorsArray,
                patterns: patternsArray,
                dateAdded: row[dateAdded],
                wearCount: row[wearCount],
                isArchived: row[isArchived],
                notes: row[notes]
            )
            items.append(item)
        }

        return items
    }

    func updateClothingItem(_ item: ClothingItem) throws {
        let colorsJson = try JSONEncoder().encode(item.colors)
        let patternsJson = try JSONEncoder().encode(item.patterns)

        let itemToUpdate = clothingItems.filter(id == item.id.uuidString)

        try db?.run(itemToUpdate.update(
            imagePath <- item.imagePath,
            category <- item.category.rawValue,
            colors <- String(data: colorsJson, encoding: .utf8) ?? "[]",
            patterns <- String(data: patternsJson, encoding: .utf8) ?? "[]",
            wearCount <- item.wearCount,
            isArchived <- item.isArchived,
            notes <- item.notes
        ))
    }

    func deleteClothingItem(_ itemId: UUID) throws {
        let itemToDelete = clothingItems.filter(id == itemId.uuidString)
        try db?.run(itemToDelete.delete())
    }

    func getClothingItem(byId itemId: UUID) throws -> ClothingItem? {
        guard let db = db else { return nil }

        let query = clothingItems.filter(id == itemId.uuidString)

        guard let row = try db.pluck(query) else { return nil }

        let colorsData = row[colors].data(using: .utf8) ?? Data()
        let patternsData = row[patterns].data(using: .utf8) ?? Data()

        let colorsArray = (try? JSONDecoder().decode([String].self, from: colorsData)) ?? []
        let patternsArray = (try? JSONDecoder().decode([String].self, from: patternsData)) ?? []

        return ClothingItem(
            id: UUID(uuidString: row[id]) ?? UUID(),
            imagePath: row[imagePath],
            category: ClothingCategory(rawValue: row[category]) ?? .other,
            colors: colorsArray,
            patterns: patternsArray,
            dateAdded: row[dateAdded],
            wearCount: row[wearCount],
            isArchived: row[isArchived],
            notes: row[notes]
        )
    }

    // MARK: - Outfits

    func insertOutfit(_ outfit: Outfit) throws {
        let itemIdsJson = try JSONEncoder().encode(outfit.itemIds.map { $0.uuidString })

        let insert = outfits.insert(
            id <- outfit.id.uuidString,
            imagePath <- outfit.imagePath,
            itemIds <- String(data: itemIdsJson, encoding: .utf8) ?? "[]",
            date <- outfit.date,
            notes <- outfit.notes,
            isFavorite <- outfit.isFavorite
        )

        try db?.run(insert)
    }

    func getAllOutfits() throws -> [Outfit] {
        guard let db = db else { return [] }

        var outfitList: [Outfit] = []

        for row in try db.prepare(outfits.order(date.desc)) {
            let itemIdsData = row[itemIds].data(using: .utf8) ?? Data()
            let itemIdsArray = (try? JSONDecoder().decode([String].self, from: itemIdsData)) ?? []

            let outfit = Outfit(
                id: UUID(uuidString: row[id]) ?? UUID(),
                imagePath: row[imagePath],
                itemIds: itemIdsArray.compactMap { UUID(uuidString: $0) },
                date: row[date],
                notes: row[notes],
                isFavorite: row[isFavorite]
            )
            outfitList.append(outfit)
        }

        return outfitList
    }

    func updateOutfit(_ outfit: Outfit) throws {
        let itemIdsJson = try JSONEncoder().encode(outfit.itemIds.map { $0.uuidString })

        let outfitToUpdate = outfits.filter(id == outfit.id.uuidString)

        try db?.run(outfitToUpdate.update(
            imagePath <- outfit.imagePath,
            itemIds <- String(data: itemIdsJson, encoding: .utf8) ?? "[]",
            date <- outfit.date,
            notes <- outfit.notes,
            isFavorite <- outfit.isFavorite
        ))
    }

    func deleteOutfit(_ outfitId: UUID) throws {
        let outfitToDelete = outfits.filter(id == outfitId.uuidString)
        try db?.run(outfitToDelete.delete())
    }

    // MARK: - Wear Records

    func insertWearRecord(_ record: WearRecord) throws {
        let insert = wearRecords.insert(
            id <- record.id.uuidString,
            itemId <- record.itemId.uuidString,
            date <- record.date,
            outfitId <- record.outfitId?.uuidString
        )

        try db?.run(insert)
    }

    func getWearRecords(forItemId itemUUID: UUID) throws -> [WearRecord] {
        guard let db = db else { return [] }

        var records: [WearRecord] = []

        let query = wearRecords.filter(itemId == itemUUID.uuidString)

        for row in try db.prepare(query) {
            let record = WearRecord(
                id: UUID(uuidString: row[id]) ?? UUID(),
                itemId: UUID(uuidString: row[itemId]) ?? UUID(),
                date: row[date],
                outfitId: row[outfitId].flatMap { UUID(uuidString: $0) }
            )
            records.append(record)
        }

        return records
    }

    func getMostWornItems(limit: Int = 10) throws -> [ClothingItem] {
        let allItems = try getAllClothingItems()
        return Array(allItems.sorted { $0.wearCount > $1.wearCount }.prefix(limit))
    }

    func getLeastWornItems(limit: Int = 10) throws -> [ClothingItem] {
        let allItems = try getAllClothingItems()
        return Array(allItems.sorted { $0.wearCount < $1.wearCount }.prefix(limit))
    }
}
