import Foundation

class AIService {
    static let shared = AIService()

    private init() {}

    func processQuery(_ query: String, completion: @escaping (AISuggestionResponse) -> Void) {
        let lowercaseQuery = query.lowercased()

        if lowercaseQuery.contains("summer") || lowercaseQuery.contains("casual") {
            processCasualSummerQuery(completion: completion)
        } else if lowercaseQuery.contains("most worn") || lowercaseQuery.contains("wear") {
            processMostWornQuery(lowercaseQuery: lowercaseQuery, completion: completion)
        } else if lowercaseQuery.contains("formal") {
            processFormalQuery(completion: completion)
        } else if lowercaseQuery.contains("work") || lowercaseQuery.contains("office") {
            processWorkQuery(completion: completion)
        } else if lowercaseQuery.contains("least worn") || lowercaseQuery.contains("haven't worn") {
            processLeastWornQuery(completion: completion)
        } else if lowercaseQuery.contains("weather") {
            processWeatherQuery(lowercaseQuery: lowercaseQuery, completion: completion)
        } else {
            processGeneralQuery(query: query, completion: completion)
        }
    }

    private func processCasualSummerQuery(completion: @escaping (AISuggestionResponse) -> Void) {
        do {
            let allItems = try DatabaseService.shared.getAllClothingItems()
            let tops = allItems.filter { $0.category == .tops }
            let bottoms = allItems.filter { $0.category == .bottoms }
            let shoes = allItems.filter { $0.category == .shoes }

            var suggestions: [OutfitSuggestion] = []

            for top in tops.prefix(3) {
                for bottom in bottoms.prefix(3) {
                    for shoe in shoes.prefix(2) {
                        let suggestion = OutfitSuggestion(
                            title: "Casual Summer Look",
                            description: "A relaxed outfit perfect for warm weather",
                            itemIds: [top.id, bottom.id, shoe.id],
                            matchReason: "Light and breathable combination"
                        )
                        suggestions.append(suggestion)
                    }
                }
            }

            let response = AISuggestionResponse(
                type: .casualSummer,
                message: "Here are some casual summer outfit ideas:",
                suggestions: Array(suggestions.prefix(6))
            )

            completion(response)
        } catch {
            completion(AISuggestionResponse(
                type: .error,
                message: "Unable to process your request. Please try again.",
                suggestions: []
            ))
        }
    }

    private func processMostWornQuery(lowercaseQuery: String, completion: @escaping (AISuggestionResponse) -> Void) {
        do {
            let mostWorn = try DatabaseService.shared.getMostWornItems(limit: 10)

            if lowercaseQuery.contains("tops") || lowercaseQuery.contains("shirts") {
                let tops = mostWorn.filter { $0.category == .tops }
                let message = tops.isEmpty
                    ? "You haven't logged any tops yet"
                    : "Your most worn tops:"

                completion(AISuggestionResponse(
                    type: .mostWorn,
                    message: message,
                    suggestions: tops.map {
                        OutfitSuggestion(
                            title: $0.category.rawValue,
                            description: "Worn \($0.wearCount) times",
                            itemIds: [$0.id],
                            matchReason: "Most frequently worn"
                        )
                    }
                ))
            } else if lowercaseQuery.contains("bottoms") || lowercaseQuery.contains("pants") {
                let bottoms = mostWorn.filter { $0.category == .bottoms }
                let message = bottoms.isEmpty
                    ? "You haven't logged any bottoms yet"
                    : "Your most worn bottoms:"

                completion(AISuggestionResponse(
                    type: .mostWorn,
                    message: message,
                    suggestions: bottoms.map {
                        OutfitSuggestion(
                            title: $0.category.rawValue,
                            description: "Worn \($0.wearCount) times",
                            itemIds: [$0.id],
                            matchReason: "Most frequently worn"
                        )
                    }
                ))
            } else {
                let message = mostWorn.isEmpty
                    ? "You haven't logged any outfits yet"
                    : "Your most worn items:"

                completion(AISuggestionResponse(
                    type: .mostWorn,
                    message: message,
                    suggestions: mostWorn.map {
                        OutfitSuggestion(
                            title: $0.category.rawValue,
                            description: "Worn \($0.wearCount) times",
                            itemIds: [$0.id],
                            matchReason: "Most frequently worn"
                        )
                    }
                ))
            }
        } catch {
            completion(AISuggestionResponse(
                type: .error,
                message: "Unable to process your request. Please try again.",
                suggestions: []
            ))
        }
    }

    private func processFormalQuery(completion: @escaping (AISuggestionResponse) -> Void) {
        do {
            let allItems = try DatabaseService.shared.getAllClothingItems()
            let tops = allItems.filter { $0.category == .tops || $0.category == .dresses }
            let bottoms = allItems.filter { $0.category == .bottoms }
            let shoes = allItems.filter { $0.category == .shoes }
            let outerwear = allItems.filter { $0.category == .outerwear }

            var suggestions: [OutfitSuggestion] = []

            for top in tops.prefix(4) {
                for bottom in bottoms.prefix(4) {
                    for shoe in shoes.prefix(2) {
                        let suggestion = OutfitSuggestion(
                            title: "Formal Look",
                            description: "Elegant outfit for formal occasions",
                            itemIds: [top.id, bottom.id, shoe.id],
                            matchReason: "Classic formal combination"
                        )
                        suggestions.append(suggestion)
                    }
                }
            }

            if !outerwear.isEmpty {
                let outerwearId = outerwear.first!.id
                suggestions = suggestions.prefix(3).map { suggestion in
                    OutfitSuggestion(
                        title: suggestion.title,
                        description: suggestion.description,
                        itemIds: suggestion.itemIds + [outerwearId],
                        matchReason: suggestion.matchReason
                    )
                }
            }

            let response = AISuggestionResponse(
                type: .formal,
                message: "Here are formal outfit suggestions:",
                suggestions: Array(suggestions.prefix(6))
            )

            completion(response)
        } catch {
            completion(AISuggestionResponse(
                type: .error,
                message: "Unable to process your request. Please try again.",
                suggestions: []
            ))
        }
    }

    private func processWorkQuery(completion: @escaping (AISuggestionResponse) -> Void) {
        do {
            let allItems = try DatabaseService.shared.getAllClothingItems()
            let tops = allItems.filter { $0.category == .tops }
            let bottoms = allItems.filter { $0.category == .bottoms }
            let shoes = allItems.filter { $0.category == .shoes }

            var suggestions: [OutfitSuggestion] = []

            for top in tops.prefix(4) {
                for bottom in bottoms.prefix(4) {
                    for shoe in shoes.prefix(2) {
                        let suggestion = OutfitSuggestion(
                            title: "Work Outfit",
                            description: "Professional look for the office",
                            itemIds: [top.id, bottom.id, shoe.id],
                            matchReason: "Office-appropriate combination"
                        )
                        suggestions.append(suggestion)
                    }
                }
            }

            let response = AISuggestionResponse(
                type: .work,
                message: "Here are work-appropriate outfit ideas:",
                suggestions: Array(suggestions.prefix(6))
            )

            completion(response)
        } catch {
            completion(AISuggestionResponse(
                type: .error,
                message: "Unable to process your request. Please try again.",
                suggestions: []
            ))
        }
    }

    private func processLeastWornQuery(completion: @escaping (AISuggestionResponse) -> Void) {
        do {
            let leastWorn = try DatabaseService.shared.getLeastWornItems(limit: 10)

            let message = leastWorn.isEmpty
                ? "You haven't logged any outfits yet"
                : "These items could use some love:"

            completion(AISuggestionResponse(
                type: .leastWorn,
                message: message,
                suggestions: leastWorn.map {
                    OutfitSuggestion(
                        title: $0.category.rawValue,
                        description: "Only worn \($0.wearCount) times",
                        itemIds: [$0.id],
                        matchReason: "Rarely worn - great choice for today!"
                    )
                }
            ))
        } catch {
            completion(AISuggestionResponse(
                type: .error,
                message: "Unable to process your request. Please try again.",
                suggestions: []
            ))
        }
    }

    private func processWeatherQuery(lowercaseQuery: String, completion: @escaping (AISuggestionResponse) -> Void) {
        let isWarm = lowercaseQuery.contains("warm") || lowercaseQuery.contains("hot") || lowercaseQuery.contains("sunny")

        do {
            let allItems = try DatabaseService.shared.getAllClothingItems()

            var filteredTops: [ClothingItem]
            var filteredOuterwear: [ClothingItem]

            if isWarm {
                filteredTops = allItems.filter { $0.category == .tops }
                filteredOuterwear = []
            } else {
                filteredTops = allItems.filter { $0.category == .tops || $0.category == .outerwear }
                filteredOuterwear = allItems.filter { $0.category == .outerwear }
            }

            let bottoms = allItems.filter { $0.category == .bottoms }
            let shoes = allItems.filter { $0.category == .shoes }

            var suggestions: [OutfitSuggestion] = []

            for top in filteredTops.prefix(3) {
                for bottom in bottoms.prefix(3) {
                    for shoe in shoes.prefix(2) {
                        var itemIds = [top.id, bottom.id, shoe.id]
                        if let outerwear = filteredOuterwear.first {
                            itemIds.append(outerwear.id)
                        }

                        let suggestion = OutfitSuggestion(
                            title: isWarm ? "Warm Weather Outfit" : "Cool Weather Outfit",
                            description: isWarm ? "Light and breathable" : "Warm and comfortable",
                            itemIds: itemIds,
                            matchReason: isWarm ? "Perfect for hot days" : "Great for cooler weather"
                        )
                        suggestions.append(suggestion)
                    }
                }
            }

            let response = AISuggestionResponse(
                type: .weather,
                message: isWarm ? "Here are outfits for warm weather:" : "Here are outfits for cool weather:",
                suggestions: Array(suggestions.prefix(6))
            )

            completion(response)
        } catch {
            completion(AISuggestionResponse(
                type: .error,
                message: "Unable to process your request. Please try again.",
                suggestions: []
            ))
        }
    }

    private func processGeneralQuery(query: String, completion: @escaping (AISuggestionResponse) -> Void) {
        do {
            let allItems = try DatabaseService.shared.getAllClothingItems()
            let outfits = try DatabaseService.shared.getAllOutfits()

            if allItems.isEmpty {
                completion(AISuggestionResponse(
                    type: .general,
                    message: "Your closet is empty! Add some outfits to get personalized suggestions.",
                    suggestions: []
                ))
                return
            }

            var randomItems = allItems.shuffled()
            var suggestions: [OutfitSuggestion] = []

            while randomItems.count >= 2 {
                let top = randomItems.removeFirst()
                let bottom = randomItems.first { $0.category == .bottoms || $0.category == .dresses } ?? randomItems.removeFirst()

                let suggestion = OutfitSuggestion(
                    title: "Mix & Match",
                    description: "Combine these items for a new look",
                    itemIds: [top.id, bottom.id],
                    matchReason: "Recommended based on your wardrobe"
                )
                suggestions.append(suggestion)

                if suggestions.count >= 4 { break }
            }

            let response = AISuggestionResponse(
                type: .general,
                message: "Here are some outfit ideas for you:",
                suggestions: suggestions
            )

            completion(response)
        } catch {
            completion(AISuggestionResponse(
                type: .error,
                message: "Unable to process your request. Please try again.",
                suggestions: []
            ))
        }
    }
}

enum SuggestionType: String, Codable {
    case casualSummer = "casual_summer"
    case mostWorn = "most_worn"
    case leastWorn = "least_worn"
    case formal = "formal"
    case work = "work"
    case weather = "weather"
    case general = "general"
    case error = "error"
}

struct AISuggestionResponse: Codable {
    let type: SuggestionType
    let message: String
    let suggestions: [OutfitSuggestion]
}

struct OutfitSuggestion: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String
    var itemIds: [UUID]
    let matchReason: String
}
