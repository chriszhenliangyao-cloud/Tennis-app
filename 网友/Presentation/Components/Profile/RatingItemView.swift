import SwiftUI

/// 单条评价展示组件
struct RatingItemView: View {
    let rating: PlayerRating
    let raterName: String
    let raterLevel: Double
    let raterAvatarURL: String?

    init(
        rating: PlayerRating,
        raterName: String,
        raterLevel: Double,
        raterAvatarURL: String? = nil
    ) {
        self.rating = rating
        self.raterName = raterName
        self.raterLevel = raterLevel
        self.raterAvatarURL = raterAvatarURL
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 评价人信息
            HStack(spacing: 12) {
                // 头像
                Circle()
                    .fill(Color.backgroundPrimary)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(String(raterName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.textSecondary)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(raterName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)

                        NTRPBadge(level: raterLevel, size: .small)
                    }

                    // 星级评分
                    HStack(spacing: 2) {
                        ForEach(0..<5) { index in
                            Image(systemName: index < Int(rating.averageRating.rounded()) ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }

                        Text(String(format: "%.1f", rating.averageRating))
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                }

                Spacer()

                // 日期
                Text(formattedDate)
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }

            // 分项评分（紧凑显示）
            HStack(spacing: 16) {
                RatingTag(label: "水平", value: rating.skillAccuracy)
                RatingTag(label: "球品", value: rating.sportsmanship)
                RatingTag(label: "守时", value: rating.punctuality)
            }

            // 评语
            if let comment = rating.comment, !comment.isEmpty {
                Text("\"\(comment)\"")
                    .font(.subheadline)
                    .foregroundColor(.textPrimary)
                    .italic()
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        if calendar.isDateInToday(rating.createdAt) {
            return "今天"
        } else if calendar.isDateInYesterday(rating.createdAt) {
            return "昨天"
        } else {
            formatter.dateFormat = "M月d日"
            return formatter.string(from: rating.createdAt)
        }
    }
}

/// 评分小标签
struct RatingTag: View {
    let label: String
    let value: Int

    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.textTertiary)

            Text("\(value)")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(ratingColor)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(ratingColor.opacity(0.1))
        .cornerRadius(4)
    }

    private var ratingColor: Color {
        switch value {
        case 5: return .green
        case 4: return .accentColor
        case 3: return .orange
        default: return .red
        }
    }
}

/// 评价列表空状态
struct EmptyRatingsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.slash")
                .font(.system(size: 48))
                .foregroundColor(.textTertiary)

            Text("暂无评价")
                .font(.headline)
                .foregroundColor(.textSecondary)

            Text("完成比赛后，球友可以互相评价\n好评越多，约球越容易")
                .font(.subheadline)
                .foregroundColor(.textTertiary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 40)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            // 有评语
            RatingItemView(
                rating: PlayerRating(
                    id: "1",
                    matchRecordId: "match_1",
                    raterId: "user_2",
                    ratedUserId: "user_1",
                    skillAccuracy: 5,
                    sportsmanship: 5,
                    punctuality: 4,
                    comment: "打得很开心，水平确实3.5，下次再约！",
                    createdAt: Date().addingTimeInterval(-86400)
                ),
                raterName: "底线高手",
                raterLevel: 4.0
            )

            // 无评语
            RatingItemView(
                rating: PlayerRating(
                    id: "2",
                    matchRecordId: "match_2",
                    raterId: "user_3",
                    ratedUserId: "user_1",
                    skillAccuracy: 4,
                    sportsmanship: 5,
                    punctuality: 5,
                    comment: nil,
                    createdAt: Date().addingTimeInterval(-172800)
                ),
                raterName: "网球小白",
                raterLevel: 3.0
            )

            // 空状态
            EmptyRatingsView()
        }
        .padding()
    }
}
