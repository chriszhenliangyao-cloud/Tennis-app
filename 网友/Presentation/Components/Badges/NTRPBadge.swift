import SwiftUI

struct NTRPBadge: View {
    let level: Double
    let size: BadgeSize

    enum BadgeSize {
        case small
        case medium
        case large

        var fontSize: Font {
            switch self {
            case .small: return .caption2
            case .medium: return .caption
            case .large: return .subheadline
            }
        }

        var padding: EdgeInsets {
            switch self {
            case .small: return EdgeInsets(top: 2, leading: 6, bottom: 2, trailing: 6)
            case .medium: return EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8)
            case .large: return EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
            }
        }
    }

    init(level: Double, size: BadgeSize = .medium) {
        self.level = level
        self.size = size
    }

    var body: some View {
        Text(levelString)
            .font(size.fontSize)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(size.padding)
            .background(Color.levelColor(for: level))
            .cornerRadius(6)
    }

    private var levelString: String {
        if level == 0 {
            return "未评估"
        }
        return String(format: "%.1f", level)
    }
}

struct LevelRangeBadge: View {
    let minLevel: Double
    let maxLevel: Double

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "chart.bar.fill")
                .font(.caption2)

            if minLevel == maxLevel {
                Text(String(format: "%.1f", minLevel))
            } else {
                Text(String(format: "%.1f-%.1f", minLevel, maxLevel))
            }
        }
        .font(.caption)
        .fontWeight(.medium)
        .foregroundColor(.textSecondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.backgroundSecondary)
        .cornerRadius(6)
    }
}

struct EloRatingBadge: View {
    let rating: Int
    let change: Int?

    var body: some View {
        HStack(spacing: 4) {
            Text("\(rating)")
                .font(.subheadline)
                .fontWeight(.semibold)

            if let change = change, change != 0 {
                Text(changeString)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(change > 0 ? .green : .red)
            }
        }
    }

    private var changeString: String {
        guard let change = change else { return "" }
        return change > 0 ? "+\(change)" : "\(change)"
    }
}

// MARK: - Previews

#Preview("NTRP Badge") {
    VStack(spacing: 16) {
        HStack(spacing: 8) {
            NTRPBadge(level: 2.5, size: .small)
            NTRPBadge(level: 3.0, size: .small)
            NTRPBadge(level: 3.5, size: .small)
            NTRPBadge(level: 4.0, size: .small)
        }

        HStack(spacing: 8) {
            NTRPBadge(level: 3.5, size: .medium)
            NTRPBadge(level: 4.0, size: .medium)
            NTRPBadge(level: 4.5, size: .medium)
        }

        HStack(spacing: 8) {
            NTRPBadge(level: 3.5, size: .large)
            NTRPBadge(level: 0, size: .large)
        }
    }
    .padding()
}

#Preview("Level Range Badge") {
    VStack(spacing: 16) {
        LevelRangeBadge(minLevel: 3.0, maxLevel: 4.0)
        LevelRangeBadge(minLevel: 3.5, maxLevel: 3.5)
    }
    .padding()
}

#Preview("ELO Rating Badge") {
    VStack(spacing: 16) {
        EloRatingBadge(rating: 1250, change: nil)
        EloRatingBadge(rating: 1275, change: 25)
        EloRatingBadge(rating: 1225, change: -25)
    }
    .padding()
}
