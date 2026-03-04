import SwiftUI

struct OutfitsView: View {
    @ObservedObject var viewModel: OutfitViewModel
    @ObservedObject var closetViewModel: ClosetViewModel

    private let columns = [
        GridItem(.flexible(), spacing: AppSpacing.md),
        GridItem(.flexible(), spacing: AppSpacing.md)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.outfits.isEmpty {
                    emptyStateView
                } else {
                    outfitsGridView
                }
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("My Outfits")
        }
    }

    private var outfitsGridView: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: AppSpacing.md) {
                ForEach(viewModel.outfits) { outfit in
                    let items = outfit.itemIds.compactMap { id in
                        closetViewModel.getItem(byId: id)
                    }

                    OutfitCard(
                        outfit: outfit,
                        items: items,
                        onTap: {
                            // Navigation handled elsewhere
                        },
                        onFavorite: {
                            viewModel.toggleFavorite(outfit)
                        }
                    )
                }
            }
            .padding(AppSpacing.md)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: AppSpacing.lg) {
            Spacer()

            Image(systemName: "rectangle.stack")
                .font(.system(size: 64))
                .foregroundColor(AppColors.textSecondary)

            VStack(spacing: AppSpacing.sm) {
                Text("No outfits yet")
                    .font(AppFonts.h2)
                    .foregroundColor(AppColors.textPrimary)

                Text("Take photos of your outfits to start building your collection")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.xl)
            }

            Spacer()
        }
    }
}

#Preview {
    OutfitsView(viewModel: OutfitViewModel(), closetViewModel: ClosetViewModel())
}
