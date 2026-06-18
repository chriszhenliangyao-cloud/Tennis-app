import SwiftUI

/// 评价汇总卡片（显示在个人资料页）
struct RatingsSummaryCard: View {
    let avgRating: Double
    let totalRatings: Int
    let skillAccuracy: Double
    let sportsmanship: Double
    let punctuality: Double
    let latestComment: String?
    let latestCommenter: String?
    let latestCommentDate: Date?
    let onTapMore: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题栏
            HStack {
                Label("球友评价", systemImage: "star.fill")
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                Spacer()

                Button(action: onTapMore) {
                    HStack(spacing: 4) {
                        Text("查看全部")
                            .font(.subheadline)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                    }
                    .foregroundColor(.accentColor)
                }
            }

            if totalRatings > 0 {
                // 有评价数据
                VStack(alignment: .leading, spacing: 16) {
                    // 综合评分
                    HStack(spacing: 12) {
                        // 星星和分数
                        HStack(spacing: 4) {
                            ForEach(0..<5) { index in
                                Image(systemName: starImageName(for: index))
                                    .font(.title3)
                                    .foregroundColor(.yellow)
                            }
                        }

                        Text(String(format: "%.1f", avgRating))
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                    }

                    Text("基于 \(totalRatings) 位球友的评价")
                        .font(.caption)
                        .foregroundColor(.textTertiary)

                    Divider()

                    // 分项评分
                    VStack(spacing: 8) {
                        RatingBarView(title: "水平符合度", rating: skillAccuracy)
                        RatingBarView(title: "球品态度", rating: sportsmanship)
                        RatingBarView(title: "守时准时", rating: punctuality)
                    }

                    // 最新评价
                    if let comment = latestComment, !comment.isEmpty {
                        Divider()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("最新评价")
                                .font(.caption)
                                .foregroundColor(.textTertiary)

                            Text("\"\(comment)\"")
                                .font(.subheadline)
                                .foregroundColor(.textPrimary)
                                .italic()

                            if let commenter = latestCommenter {
                                HStack {
                                    Spacer()
                                    Text("— \(commenter)")
                                        .font(.caption)
                                        .foregroundColor(.textSecondary)

                                    if let date = latestCommentDate {
                                        Text("·")
                                            .foregroundColor(.textTertiary)
                                        Text(formatDate(date))
                                            .font(.caption)
                                            .foregroundColor(.textTertiary)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(Color.backgroundPrimary)
                        .cornerRadius(8)
                    }
                }
            } else {
                // 暂无评价
                VStack(spacing: 12) {
                    Image(systemName: "star.slash")
                        .font(.system(size: 32))
                        .foregroundColor(.textTertiary)

                    Text("暂无评价")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)

                    Text("完成比赛后，球友可以互相评价")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }

    private func starImageName(for index: Int) -> String {
        let fullStars = Int(avgRating)
        let hasHalfStar = avgRating - Double(fullStars) >= 0.5

        if index < fullStars {
            return "star.fill"
        } else if index == fullStars && hasHalfStar {
            return "star.leadinghalf.filled"
        } else {
            return "star"
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else {
            formatter.dateFormat = "M月d日"
            return formatter.string(from: date)
        }
    }
}

// MARK: - Preview

#Preview("有评价") {
    ScrollView {
        RatingsSummaryCard(
            avgRating: 4.8,
            totalRatings: 23,
            skillAccuracy: 4.9,
            sportsmanship: 4.8,
            punctuality: 4.7,
            latestComment: "打得很开心，水平确实3.5，下次再约！",
            latestCommenter: "底线高手",
            latestCommentDate: Date().addingTimeInterval(-86400),
            onTapMore: { print("查看更多") }
        )
        .padding()
    }
}

#Preview("无评价") {
    RatingsSummaryCard(
        avgRating: 0,
        totalRatings: 0,
        skillAccuracy: 0,
        sportsmanship: 0,
        punctuality: 0,
        latestComment: nil,
        latestCommenter: nil,
        latestCommentDate: nil,
        onTapMore: { print("查看更多") }
    )
    .padding()
}
