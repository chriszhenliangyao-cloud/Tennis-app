import Foundation

/// 对手评价
struct PlayerRating: Identifiable, Codable, Equatable {
    let id: String
    let matchRecordId: String       // 关联比赛记录
    let raterId: String             // 评价人 ID
    let ratedUserId: String         // 被评价人 ID

    var skillAccuracy: Int          // 水平符合度 (1-5)
    var sportsmanship: Int          // 球品态度 (1-5)
    var punctuality: Int            // 守时准时 (1-5)
    var comment: String?            // 可选文字评价

    let createdAt: Date

    // MARK: - Computed Properties

    var averageRating: Double {
        return Double(skillAccuracy + sportsmanship + punctuality) / 3.0
    }

    var isComplete: Bool {
        return skillAccuracy > 0 && sportsmanship > 0 && punctuality > 0
    }
}

// MARK: - Factory Method

extension PlayerRating {
    static func create(
        matchRecordId: String,
        raterId: String,
        ratedUserId: String,
        skillAccuracy: Int = 0,
        sportsmanship: Int = 0,
        punctuality: Int = 0,
        comment: String? = nil
    ) -> PlayerRating {
        return PlayerRating(
            id: UUID().uuidString,
            matchRecordId: matchRecordId,
            raterId: raterId,
            ratedUserId: ratedUserId,
            skillAccuracy: skillAccuracy,
            sportsmanship: sportsmanship,
            punctuality: punctuality,
            comment: comment,
            createdAt: Date()
        )
    }
}

// MARK: - Preview Data

extension PlayerRating {
    static let preview = PlayerRating(
        id: "rating_1",
        matchRecordId: "record_1",
        raterId: "user_1",
        ratedUserId: "user_2",
        skillAccuracy: 4,
        sportsmanship: 5,
        punctuality: 5,
        comment: "打得很开心，下次再约！",
        createdAt: Date()
    )
}
