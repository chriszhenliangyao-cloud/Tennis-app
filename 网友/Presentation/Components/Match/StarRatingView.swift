import SwiftUI

/// 星级评分组件
struct StarRatingView: View {
    let title: String
    let subtitle: String?
    @Binding var rating: Int
    let maxRating: Int

    init(
        title: String,
        subtitle: String? = nil,
        rating: Binding<Int>,
        maxRating: Int = 5
    ) {
        self.title = title
        self.subtitle = subtitle
        self._rating = rating
        self.maxRating = maxRating
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 标题
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.textPrimary)

            // 星星
            HStack(spacing: 8) {
                ForEach(1...maxRating, id: \.self) { index in
                    Image(systemName: index <= rating ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundColor(index <= rating ? .yellow : .gray.opacity(0.3))
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                rating = index
                            }
                        }
                }

                Spacer()
            }

            // 副标题说明
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
        }
    }
}

/// 只读星级显示组件
struct StarRatingDisplay: View {
    let rating: Double
    let maxRating: Int
    let size: StarSize

    enum StarSize {
        case small
        case medium
        case large

        var font: Font {
            switch self {
            case .small: return .caption
            case .medium: return .body
            case .large: return .title2
            }
        }

        var spacing: CGFloat {
            switch self {
            case .small: return 2
            case .medium: return 4
            case .large: return 6
            }
        }
    }

    init(rating: Double, maxRating: Int = 5, size: StarSize = .medium) {
        self.rating = rating
        self.maxRating = maxRating
        self.size = size
    }

    var body: some View {
        HStack(spacing: size.spacing) {
            ForEach(1...maxRating, id: \.self) { index in
                starImage(for: index)
                    .font(size.font)
                    .foregroundColor(.yellow)
            }
        }
    }

    @ViewBuilder
    private func starImage(for index: Int) -> some View {
        let fillAmount = rating - Double(index - 1)

        if fillAmount >= 1 {
            Image(systemName: "star.fill")
        } else if fillAmount > 0 {
            Image(systemName: "star.leadinghalf.filled")
        } else {
            Image(systemName: "star")
                .foregroundColor(.gray.opacity(0.3))
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 24) {
        // 可交互评分
        StarRatingPreviewWrapper()

        Divider()

        // 只读显示
        VStack(alignment: .leading, spacing: 12) {
            Text("只读显示")
                .font(.headline)

            HStack {
                Text("4.5分")
                StarRatingDisplay(rating: 4.5, size: .medium)
            }

            HStack {
                Text("3.0分")
                StarRatingDisplay(rating: 3.0, size: .small)
            }

            HStack {
                Text("2.5分")
                StarRatingDisplay(rating: 2.5, size: .large)
            }
        }
    }
    .padding()
}

struct StarRatingPreviewWrapper: View {
    @State private var skillRating = 4
    @State private var attitudeRating = 5
    @State private var punctualityRating = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("评价对手")
                .font(.headline)

            StarRatingView(
                title: "水平符合度",
                subtitle: "实际水平与标注是否相符",
                rating: $skillRating
            )

            StarRatingView(
                title: "球品态度",
                subtitle: "比赛中的态度和礼仪",
                rating: $attitudeRating
            )

            StarRatingView(
                title: "守时准时",
                subtitle: "是否按时到场",
                rating: $punctualityRating
            )
        }
    }
}
