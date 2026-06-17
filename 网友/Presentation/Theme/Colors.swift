import SwiftUI

extension Color {
    // MARK: - Brand Colors

    /// Primary brand color - Tennis court green
    static let brandPrimary = Color("BrandPrimary", bundle: nil)

    /// Secondary brand color
    static let brandSecondary = Color("BrandSecondary", bundle: nil)

    // MARK: - Semantic Colors

    /// Background colors
    static let backgroundPrimary = Color(uiColor: .systemBackground)
    static let backgroundSecondary = Color(uiColor: .secondarySystemBackground)
    static let backgroundTertiary = Color(uiColor: .tertiarySystemBackground)

    /// Text colors
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let textTertiary = Color(uiColor: .tertiaryLabel)

    // MARK: - Level Colors

    /// Get color for NTRP level
    static func levelColor(for ntrp: Double) -> Color {
        switch ntrp {
        case 0..<2.5:
            return .gray
        case 2.5..<3.0:
            return .green
        case 3.0..<3.5:
            return .blue
        case 3.5..<4.0:
            return .purple
        case 4.0..<4.5:
            return .orange
        case 4.5..<5.0:
            return .red
        case 5.0...:
            return .pink
        default:
            return .gray
        }
    }

    // MARK: - Status Colors

    static let statusOpen = Color.green
    static let statusFull = Color.orange
    static let statusCompleted = Color.gray
    static let statusCancelled = Color.red
}

// MARK: - Gradient Definitions

extension LinearGradient {
    static let brandGradient = LinearGradient(
        colors: [.accentColor, .accentColor.opacity(0.8)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [Color.backgroundSecondary, Color.backgroundTertiary],
        startPoint: .top,
        endPoint: .bottom
    )
}
