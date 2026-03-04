import SwiftUI

struct ClosetView: View {
    @ObservedObject var viewModel: ClosetViewModel
    @State private var selectedItem: ClothingItem?
    @State private var showingItemDetail = false

    private let columns = [
        GridItem(.flexible(), spacing: AppSpacing.md),
        GridItem(.flexible(), spacing: AppSpacing.md)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                categoryFilterView

                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.filteredItems.isEmpty {
                    emptyStateView
                } else {
                    itemsGridView
                }
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("My Closet")
            .searchable(text: $viewModel.searchText, prompt: "Search items...")
            .sheet(isPresented: $showingItemDetail) {
                if let item = selectedItem {
                    ItemDetailView(item: item, viewModel: viewModel)
                }
            }
        }
    }

    private var categoryFilterView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.sm) {
                CategoryFilterChip(
                    title: "All",
                    isSelected: viewModel.selectedCategory == nil
                ) {
                    viewModel.selectedCategory = nil
                }

                ForEach(ClothingCategory.allCases, id: \.self) { category in
                    CategoryFilterChip(
                        title: category.rawValue,
                        isSelected: viewModel.selectedCategory == category
                    ) {
                        viewModel.selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
        }
        .background(Color.white)
    }

    private var itemsGridView: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: AppSpacing.md) {
                ForEach(viewModel.filteredItems) { item in
                    ClosetItemView(item: item)
                        .onTapGesture {
                            selectedItem = item
                            showingItemDetail = true
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                viewModel.deleteItem(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(AppSpacing.md)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: AppSpacing.lg) {
            Spacer()

            Image(systemName: "tshirt")
                .font(.system(size: 64))
                .foregroundColor(AppColors.textSecondary)

            VStack(spacing: AppSpacing.sm) {
                Text("Your closet is empty")
                    .font(AppFonts.h2)
                    .foregroundColor(AppColors.textPrimary)

                Text("Take a photo of your outfit to start cataloguing your wardrobe")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.xl)
            }

            Spacer()
        }
    }
}

struct CategoryFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .background(isSelected ? AppColors.accent : Color.gray.opacity(0.1))
                .foregroundColor(isSelected ? .white : AppColors.textPrimary)
                .cornerRadius(20)
        }
    }
}

#Preview {
    ClosetView(viewModel: ClosetViewModel())
}
