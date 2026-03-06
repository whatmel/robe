import SwiftUI

struct OutfitDetailView: View {
    let outfit: Outfit
    let items: [ClothingItem]
    @ObservedObject var outfitViewModel: OutfitViewModel
    @ObservedObject var closetViewModel: ClosetViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    imageSection

                    detailsSection

                    itemsSection

                    deleteButton
                }
                .padding(AppSpacing.md)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Outfit Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Delete Outfit", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    outfitViewModel.deleteOutfit(outfit)
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to delete this outfit? This action cannot be undone.")
            }
        }
    }

    private var imageSection: some View {
        VStack(spacing: AppSpacing.md) {
            if let image = ImageService.shared.loadImage(fromPath: outfit.imagePath) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 350)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 250)
                    .cornerRadius(16)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    )
            }
        }
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack {
                Text("Date")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)

                Spacer()

                Text(outfit.date.formatted())
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textPrimary)
            }

            Divider()

            HStack {
                Text("Items")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)

                Spacer()

                Text("\(items.count)")
                    .font(AppFonts.body)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.accent)
            }

            if let notes = outfit.notes, !notes.isEmpty {
                Divider()

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Notes")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.textSecondary)

                    Text(notes)
                        .font(AppFonts.body)
                        .foregroundColor(AppColors.textPrimary)
                }
            }
        }
        .padding(AppSpacing.md)
        .background(Color.white)
        .cornerRadius(12)
    }

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Items in this outfit")
                .font(AppFonts.h3)
                .foregroundColor(AppColors.textPrimary)

            if items.isEmpty {
                Text("No items associated")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)
            } else {
                ForEach(items) { item in
                    HStack(spacing: AppSpacing.md) {
                        if let image = ImageService.shared.loadImage(fromPath: item.imagePath) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                                .clipped()
                        } else {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                        }

                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            CategoryBadge(category: item.category)

                            Text("\(item.wearCount) total wears")
                                .font(AppFonts.caption)
                                .foregroundColor(AppColors.textSecondary)
                        }

                        Spacer()
                    }
                    .padding(AppSpacing.sm)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                }
            }
        }
        .padding(AppSpacing.md)
        .background(Color.white)
        .cornerRadius(12)
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            showingDeleteAlert = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Delete Outfit")
            }
            .font(AppFonts.body)
            .frame(maxWidth: .infinity)
            .padding(AppSpacing.md)
            .background(Color.red.opacity(0.1))
            .foregroundColor(.red)
            .cornerRadius(12)
        }
    }
}

#Preview {
    OutfitDetailView(
        outfit: Outfit(
            imagePath: "",
            itemIds: [],
            date: Date()
        ),
        items: [],
        outfitViewModel: OutfitViewModel(),
        closetViewModel: ClosetViewModel()
    )
}
