import SwiftUI

struct OutfitCard: View {
    let outfit: Outfit
    let items: [ClothingItem]
    let onTap: () -> Void
    let onFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            ZStack(alignment: .topTrailing) {
                if let image = ImageService.shared.loadImage(fromPath: outfit.imagePath) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 180)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 180)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                        )
                }

                Button(action: onFavorite) {
                    Image(systemName: outfit.isFavorite ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundColor(outfit.isFavorite ? .red : .white)
                        .padding(8)
                        .background(Color.black.opacity(0.3))
                        .clipShape(Circle())
                }
                .padding(AppSpacing.sm)
            }
            .cornerRadius(12)

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(outfit.date.formatted())
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.textSecondary)

                if !items.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AppSpacing.xs) {
                            ForEach(items.prefix(4)) { item in
                                CategoryBadge(category: item.category)
                            }
                            if items.count > 4 {
                                Text("+\(items.count - 4)")
                                    .font(AppFonts.caption)
                                    .foregroundColor(AppColors.textSecondary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(4)
                            }
                        }
                    }
                }

                if let notes = outfit.notes, !notes.isEmpty {
                    Text(notes)
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.textSecondary)
                        .lineLimit(2)
                }
            }
            .padding(.horizontal, AppSpacing.xs)
        }
        .onTapGesture(perform: onTap)
    }
}

#Preview {
    OutfitCard(
        outfit: Outfit(
            imagePath: "",
            itemIds: [],
            date: Date()
        ),
        items: [],
        onTap: {},
        onFavorite: {}
    )
    .padding()
}
