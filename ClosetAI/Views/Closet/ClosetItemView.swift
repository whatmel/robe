import SwiftUI

struct ClosetItemView: View {
    let item: ClothingItem

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            ZStack(alignment: .bottomLeading) {
                if let image = ImageService.shared.loadImage(fromPath: item.imagePath) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 160)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 160)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                        )
                }

                LinearGradient(
                    gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.5)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 60)
            }
            .cornerRadius(12)

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                CategoryBadge(category: item.category)

                HStack {
                    Image(systemName: "eye")
                        .font(.caption2)
                    Text("\(item.wearCount) wears")
                        .font(AppFonts.caption)
                }
                .foregroundColor(AppColors.textSecondary)
            }
        }
    }
}

#Preview {
    ClosetItemView(item: ClothingItem(
        imagePath: "",
        category: .tops,
        wearCount: 5
    ))
    .frame(width: 170)
    .padding()
}
