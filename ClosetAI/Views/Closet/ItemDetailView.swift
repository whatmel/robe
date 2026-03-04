import SwiftUI

struct ItemDetailView: View {
    let item: ClothingItem
    @ObservedObject var viewModel: ClosetViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    imageSection

                    detailsSection

                    colorsSection

                    wearHistorySection

                    deleteButton
                }
                .padding(AppSpacing.md)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Item Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Delete Item", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    viewModel.deleteItem(item)
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to delete this item? This action cannot be undone.")
            }
        }
    }

    private var imageSection: some View {
        VStack(spacing: AppSpacing.md) {
            if let image = ImageService.shared.loadImage(fromPath: item.imagePath) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 300)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 200)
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
                Text("Category")
                    .font(AppFonts.h3)
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                CategoryBadge(category: item.category)
            }

            Divider()

            HStack {
                Text("Added")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)

                Spacer()

                Text(item.dateAdded.formatted())
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textPrimary)
            }

            Divider()

            HStack {
                Text("Times Worn")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)

                Spacer()

                Text("\(item.wearCount)")
                    .font(AppFonts.body)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.accent)
            }
        }
        .padding(AppSpacing.md)
        .background(Color.white)
        .cornerRadius(12)
    }

    private var colorsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Colors")
                .font(AppFonts.h3)
                .foregroundColor(AppColors.textPrimary)

            if item.colors.isEmpty {
                Text("No colors detected")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)
            } else {
                FlowLayout(spacing: AppSpacing.sm) {
                    ForEach(item.colors, id: \.self) { color in
                        Text(color)
                            .font(AppFonts.caption)
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, AppSpacing.xs)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
        }
        .padding(AppSpacing.md)
        .background(Color.white)
        .cornerRadius(12)
    }

    private var wearHistorySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Wear History")
                .font(AppFonts.h3)
                .foregroundColor(AppColors.textPrimary)

            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(AppColors.accent)
                Text("Last worn: Today")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textSecondary)

                Spacer()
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
                Text("Delete Item")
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

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.width ?? 0,
            spacing: spacing,
            subviews: subviews
        )
        return CGSize(width: proposal.width ?? 0, height: result.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            spacing: spacing,
            subviews: subviews
        )

        for (index, subview) in subviews.enumerated() {
            let point = result.positions[index]
            subview.place(
                at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y),
                proposal: ProposedViewSize(subview.sizeThatFits(.unspecified))
            )
        }
    }

    struct FlowResult {
        var positions: [CGPoint] = []
        var height: CGFloat = 0

        init(in width: CGFloat, spacing: CGFloat, subviews: Subviews) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > width && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }

                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }

            height = y + rowHeight
        }
    }
}

#Preview {
    ItemDetailView(
        item: ClothingItem(
            imagePath: "",
            category: .tops,
            colors: ["Blue", "White"],
            wearCount: 5
        ),
        viewModel: ClosetViewModel()
    )
}
