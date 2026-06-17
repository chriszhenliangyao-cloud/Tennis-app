import SwiftUI

/// 评分条形图组件
struct RatingBarView: View {
    let title: String
    let rating: Double
    let maxRating: Double

    init(title: String, rating: Double, maxRating: Double = 5.0) {
        self.title = title
        self.rating = rating
        self.maxRating = maxRating
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .frame(width: 70, alignment: .leading)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景条
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.backgroundSecondary)
                        .frame(height: 8)

                    // 填充条
                    RoundedRectangle(cornerRadius: 4)
                        .fill(ratingColor)
                        .frame(width: fillWidth(in: geometry.size.width), height: 8)
                }
            }
            .frame(height: 8)

            Text(String(format: "%.1f", rating))
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.textPrimary)
                .frame(width: 30, alignment: .trailing)
        }
    }

    private func fillWidth(in totalWidth: CGFloat) -> CGFloat {
        let percentage = min(rating / maxRating, 1.0)
        return totalWidth * CGFloat(percentage)
    }

    private var ratingColor: Color {
        if rating >= 4.5 {
            return .green
        } else if rating >= 3.5 {
            return .accentColor
        } else if rating >= 2.5 {
            return .orange
        } else {
            return .red
        }
    }
}

/// 紧凑版评分条（用于小空间）
struct RatingBarCompact: View {
    let rating: Double
    let maxRating: Double

    init(rating: Double, maxRating: Double = 5.0) {
        self.rating = rating
        self.maxRating = maxRating
    }

    var body: some View {
        HStack(spacing: 4) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.backgroundSecondary)
                        .frame(height: 4)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(ratingColor)
                        .frame(width: fillWidth(in: geometry.size.width), height: 4)
                }
            }
            .frame(height: 4)

            Text(String(format: "%.1f", rating))
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
    }

    private func fillWidth(in totalWidth: CGFloat) -> CGFloat {
        let percentage = min(rating / maxRating, 1.0)
        return totalWidth * CGFloat(percentage)
    }

    private var ratingColor: Color {
        if rating >= 4.5 {
            return .green
        } else if rating >= 3.5 {
            return .accentColor
        } else if rating >= 2.5 {
            return .orange
        } else {
            return .red
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        RatingBarView(title: "水平符合度", rating: 4.9)
        RatingBarView(title: "球品态度", rating: 4.5)
        RatingBarView(title: "守时准时", rating: 3.8)
        RatingBarView(title: "低分示例", rating: 2.0)

        Divider()

        HStack {
            Text("紧凑版：")
            RatingBarCompact(rating: 4.5)
                .frame(width: 80)
        }
    }
    .padding()
}
