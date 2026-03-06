import Foundation
import Combine

class SuggestionsViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var currentResponse: AISuggestionResponse?
    @Published var errorMessage: String?

    @Published var suggestions: [OutfitSuggestion] = []
    @Published var queryText = ""
    @Published var message = ""

    let quickSuggestions = [
        "Casual summer outfits",
        "Most worn tops",
        "Formal wear",
        "Work outfits",
        "Least worn items"
    ]

    func processQuery(_ query: String) {
        isLoading = true
        errorMessage = nil

        AIService.shared.processQuery(query) { [weak self] response in
            DispatchQueue.main.async {
                self?.isLoading = false

                if response.type == .error {
                    self?.errorMessage = response.message
                } else {
                    self?.suggestions = response.suggestions
                    self?.message = response.message
                    self?.currentResponse = response
                }
            }
        }
    }

    func clearResults() {
        suggestions = []
        message = ""
        currentResponse = nil
        errorMessage = nil
    }

    func loadItemsForSuggestion(_ suggestion: OutfitSuggestion, closetViewModel: ClosetViewModel) -> [ClothingItem] {
        var items: [ClothingItem] = []

        for itemId in suggestion.itemIds {
            if let item = closetViewModel.getItem(byId: itemId) {
                items.append(item)
            }
        }

        return items
    }
}
