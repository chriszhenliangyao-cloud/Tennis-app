import SwiftUI

/// 个人资料统计数据行（四格布局）
struct ProfileStatsRow: View {
    let matches: Int
    let wins: Int
    let winRate: String
    let avgRating: Double?

    var body: some View {
        HStack(spacing: 0) {
            ProfileStatItem(value: "\(matches)", label: "比赛")

            Divider()
                .frame(height: 30)

            ProfileStatItem(value: "\(wins)", label: "胜场")

            Divider()
                .frame(height: 30)

            ProfileStatItem(value: winRate, label: "胜率")

            Divider()
                .frame(height: 30)

            if let rating = avgRating, rating > 0 {
                ProfileStatItem(
                    value: String(format: "%.1f", rating),
                    label: "评分",
                    valueColor: ratingColor(rating)
                )
            } else {
                ProfileStatItem(value: "-", label: "评分", valueColor: .textTertiary)
            }
        }
        .padding(.vertical, 12)
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    private func ratingColor(_ rating: Double) -> Color {
        if rating >= 4.5 {
            return .green
        } else if rating >= 3.5 {
            return .accentColor
        } else {
            return .orange
        }
    }
}

/// 单个统计项
struct ProfileStatItem: View {
    let value: String
    let label: String
    var valueColor: Color = .textPrimary

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(valueColor)

            Text(label)
                .font(.caption)
                .foregroundColor(.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 可点击的统计项（用于跳转详情）
struct ProfileTappableStatItem: View {
    let value: String
    let label: String
    var valueColor: Color = .textPrimary
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(valueColor)

                Text(label)
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // 有评分
        ProfileStatsRow(
            matches: 23,
            wins: 15,
            winRate: "65%",
            avgRating: 4.8
        )

        // 无评分（新用户）
        ProfileStatsRow(
            matches: 2,
            wins: 1,
            winRate: "50%",
            avgRating: nil
        )

        // 零数据
        ProfileStatsRow(
            matches: 0,
            wins: 0,
            winRate: "0%",
            avgRating: nil
        )
    }
    .padding()
}
