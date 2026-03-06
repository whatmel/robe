import SwiftUI

struct CategoryBadge: View {
    let category: ClothingCategory

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: category.icon)
                .font(.caption2)
            Text(category.rawValue)
                .font(AppFonts.caption)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(categoryColor.opacity(0.15))
        .foregroundColor(categoryColor)
        .cornerRadius(8)
    }

    private var categoryColor: Color {
        switch category {
        case .tops:
            return .blue
        case .bottoms:
            return .green
        case .dresses:
            return .purple
        case .outerwear:
            return .orange
        case .shoes:
            return .brown
        case .accessories:
            return .pink
        case .other:
            return .gray
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        ForEach(ClothingCategory.allCases, id: \.self) { category in
            CategoryBadge(category: category)
        }
    }
    .padding()
}
