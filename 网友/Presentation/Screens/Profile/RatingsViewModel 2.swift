import SwiftUI

/// 评价详情数据（包含评价人信息）
struct RatingWithRater: Identifiable {
    let id: String
    let rating: PlayerRating
    let raterName: String
    let raterLevel: Double
    let raterAvatarURL: String?

    init(rating: PlayerRating, raterName: String, raterLevel: Double, raterAvatarURL: String? = nil) {
        self.id = rating.id
        self.rating = rating
        self.raterName = raterName
        self.raterLevel = raterLevel
        self.raterAvatarURL = raterAvatarURL
    }
}

@MainActor
class RatingsViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var ratings: [RatingWithRater] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    let userId: String

    // MARK: - Computed Properties

    /// 综合平均分
    var avgRating: Double {
        guard !ratings.isEmpty else { return 0 }
        let total = ratings.reduce(0.0) { $0 + $1.rating.averageRating }
        return total / Double(ratings.count)
    }

    /// 总评价数
    var totalRatings: Int {
        ratings.count
    }

    /// 水平符合度平均分
    var avgSkillAccuracy: Double {
        guard !ratings.isEmpty else { return 0 }
        let total = ratings.reduce(0) { $0 + $1.rating.skillAccuracy }
        return Double(total) / Double(ratings.count)
    }

    /// 球品态度平均分
    var avgSportsmanship: Double {
        guard !ratings.isEmpty else { return 0 }
        let total = ratings.reduce(0) { $0 + $1.rating.sportsmanship }
        return Double(total) / Double(ratings.count)
    }

    /// 守时准时平均分
    var avgPunctuality: Double {
        guard !ratings.isEmpty else { return 0 }
        let total = ratings.reduce(0) { $0 + $1.rating.punctuality }
        return Double(total) / Double(ratings.count)
    }

    // MARK: - Initialization

    init(userId: String) {
        self.userId = userId
    }

    // MARK: - Methods

    func loadRatings() async {
        isLoading = true
        errorMessage = nil

        do {
            // TODO: 从 Firestore 加载数据
            try await Task.sleep(nanoseconds: 500_000_000)

            // 模拟数据
            ratings = RatingWithRater.previewList

            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "加载失败，请重试"
        }
    }

    func refresh() async {
        await loadRatings()
    }
}

// MARK: - Preview Data

extension RatingWithRater {
    static var previewList: [RatingWithRater] {
        [
            RatingWithRater(
                rating: PlayerRating(
                    id: "rating_1",
                    matchRecordId: "match_1",
                    raterId: "user_2",
                    ratedUserId: "current_user",
                    skillAccuracy: 5,
                    sportsmanship: 5,
                    punctuality: 5,
                    comment: "打得很开心，水平确实3.5，下次再约！",
                    createdAt: Date().addingTimeInterval(-86400)
                ),
                raterName: "底线高手",
                raterLevel: 4.0
            ),
            RatingWithRater(
                rating: PlayerRating(
                    id: "rating_2",
                    matchRecordId: "match_2",
                    raterId: "user_3",
                    ratedUserId: "current_user",
                    skillAccuracy: 4,
                    sportsmanship: 5,
                    punctuality: 5,
                    comment: "很有耐心的球友",
                    createdAt: Date().addingTimeInterval(-172800)
                ),
                raterName: "网球小白",
                raterLevel: 3.0
            ),
            RatingWithRater(
                rating: PlayerRating(
                    id: "rating_3",
                    matchRecordId: "match_3",
                    raterId: "user_4",
                    ratedUserId: "current_user",
                    skillAccuracy: 5,
                    sportsmanship: 4,
                    punctuality: 5,
                    comment: nil,
                    createdAt: Date().addingTimeInterval(-259200)
                ),
                raterName: "快乐网球",
                raterLevel: 3.5
            ),
            RatingWithRater(
                rating: PlayerRating(
                    id: "rating_4",
                    matchRecordId: "match_4",
                    raterId: "user_5",
                    ratedUserId: "current_user",
                    skillAccuracy: 5,
                    sportsmanship: 5,
                    punctuality: 4,
                    comment: "发球很稳定，下次要好好学习一下",
                    createdAt: Date().addingTimeInterval(-345600)
                ),
                raterName: "发球大师",
                raterLevel: 4.5
            )
        ]
    }
}
