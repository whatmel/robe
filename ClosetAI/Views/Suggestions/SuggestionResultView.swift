import SwiftUI

struct SuggestionResultView: View {
    let suggestion: OutfitSuggestion
    @ObservedObject var closetViewModel: ClosetViewModel
    @ObservedObject var outfitViewModel: OutfitViewModel
    @State private var showingSaveAlert = false

    private var items: [ClothingItem] {
        var result: [ClothingItem] = []
        for itemId in suggestion.itemIds {
            if let item = closetViewModel.getItem(byId: itemId) {
                result.append(item)
            }
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            headerSection

            if !items.isEmpty {
                itemsGrid
            }

            matchReasonSection

            actionButton
        }
        .padding(AppSpacing.md)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        .padding(.horizontal, AppSpacing.md)
        .alert("Outfit Saved!", isPresented: $showingSaveAlert) {
            Button("OK") {}
        } message: {
            Text("This outfit has been added to your collection.")
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(suggestion.title)
                .font(AppFonts.h3)
                .foregroundColor(AppColors.textPrimary)

            Text(suggestion.description)
                .font(AppFonts.body)
                .foregroundColor(AppColors.textSecondary)
        }
    }

    private var itemsGrid: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.sm) {
                ForEach(items) { item in
                    VStack(spacing: AppSpacing.xs) {
                        if let image = ImageService.shared.loadImage(fromPath: item.imagePath) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipped()
                                .cornerRadius(8)
                        } else {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 80, height: 80)
                                .cornerRadius(8)
                        }

                        CategoryBadge(category: item.category)
                    }
                }
            }
        }
    }

    private var matchReasonSection: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "sparkles")
                .font(.caption)
                .foregroundColor(AppColors.accent)

            Text(suggestion.matchReason)
                .font(AppFonts.caption)
                .foregroundColor(AppColors.textSecondary)
        }
    }

    private var actionButton: some View {
        Button {
            saveAsOutfit()
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Save This Outfit")
            }
            .font(AppFonts.body)
            .fontWeight(.medium)
            .frame(maxWidth: .infinity)
            .padding(AppSpacing.sm)
            .background(AppColors.accent.opacity(0.1))
            .foregroundColor(AppColors.accent)
            .cornerRadius(8)
        }
    }

    private func saveAsOutfit() {
        guard !items.isEmpty else { return }

        if let firstImage = items.first,
           let image = ImageService.shared.loadImage(fromPath: firstImage.imagePath) {
            let outfitId = UUID()
            let resizedImage = ImageService.shared.resizeImage(image, toMaxDimension: 800)

            if let savedPath = ImageService.shared.saveImage(resizedImage, withId: outfitId) {
                let newOutfit = Outfit(
                    id: outfitId,
                    imagePath: savedPath,
                    itemIds: items.map { $0.id },
                    date: Date(),
                    notes: suggestion.title
                )

                do {
                    try DatabaseService.shared.insertOutfit(newOutfit)
                    outfitViewModel.loadOutfits()
                    showingSaveAlert = true
                } catch {
                    print("Error saving outfit: \(error)")
                }
            }
        }
    }
}

#Preview {
    SuggestionResultView(
        suggestion: OutfitSuggestion(
            title: "Casual Summer Look",
            description: "A relaxed outfit perfect for warm weather",
            itemIds: [],
            matchReason: "Light and breathable combination"
        ),
        closetViewModel: ClosetViewModel(),
        outfitViewModel: OutfitViewModel()
    )
    .padding()
}
