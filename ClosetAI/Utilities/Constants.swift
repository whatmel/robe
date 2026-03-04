import Foundation
import SwiftUI

enum AppColors {
    static let primary = Color(hex: "1A1A2E")
    static let secondary = Color(hex: "16213E")
    static let accent = Color(hex: "E94560")
    static let background = Color(hex: "F8F9FA")
    static let cardBackground = Color.white
    static let textPrimary = Color(hex: "1A1A2E")
    static let textSecondary = Color(hex: "6C757D")
}

enum AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}

enum AppFonts {
    static let h1: Font = .system(size: 28, weight: .bold, design: .default)
    static let h2: Font = .system(size: 22, weight: .bold, design: .default)
    static let h3: Font = .system(size: 18, weight: .semibold, design: .default)
    static let body: Font = .system(size: 16, weight: .regular, design: .default)
    static let caption: Font = .system(size: 12, weight: .regular, design: .default)
}
