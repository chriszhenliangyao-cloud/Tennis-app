import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: String
    var wechatOpenId: String
    var wechatUnionId: String?
    var nickname: String
    var avatarURL: String?
    var gender: Gender
    var birthYear: Int?
    var city: String
    var district: String?

    // Tennis related
    var ntrpLevel: Double
    var ntrpSource: NTRPSource
    var eloRating: Int
    var totalMatches: Int
    var wins: Int
    var losses: Int
    var playStyle: PlayStyle?
    var preferredHand: Hand
    var yearsPlaying: Int?

    // Preferences
    var preferredTimes: [TimeSlot]
    var preferredCourtIds: [String]
    var maxTravelDistance: Int  // km

    // Social
    var bio: String?
    var isVerified: Bool
    var reputation: Double  // 0-5

    // Rating & Confidence (from opponent ratings)
    var ntrpConfidence: Double      // 水平可信度 (0-100)
    var totalRatingsReceived: Int   // 收到的评价数
    var avgSkillRating: Double      // 平均水平评分 (1-5)
    var avgSportsmanship: Double    // 平均球品评分 (1-5)
    var avgPunctuality: Double      // 平均守时评分 (1-5)

    let createdAt: Date
    var updatedAt: Date
    var lastActiveAt: Date

    // MARK: - Computed Properties

    var winRate: Double {
        guard totalMatches > 0 else { return 0 }
        return Double(wins) / Double(totalMatches)
    }

    var winRatePercentage: String {
        return String(format: "%.0f%%", winRate * 100)
    }

    var ntrpDisplayString: String {
        return String(format: "%.1f", ntrpLevel)
    }

    var eloDisplayString: String {
        return "\(eloRating)"
    }

    var isNewUser: Bool {
        return totalMatches < 5
    }

    var levelBadge: String {
        switch ntrpLevel {
        case 0..<2.5: return "初学者"
        case 2.5..<3.0: return "入门"
        case 3.0..<3.5: return "初级"
        case 3.5..<4.0: return "中级"
        case 4.0..<4.5: return "中高级"
        case 4.5..<5.0: return "高级"
        case 5.0...: return "专业"
        default: return "未评估"
        }
    }
}

// MARK: - Default Values

extension User {
    static func createNew(
        id: String,
        wechatOpenId: String,
        nickname: String,
        avatarURL: String?,
        gender: Gender,
        city: String
    ) -> User {
        let now = Date()
        return User(
            id: id,
            wechatOpenId: wechatOpenId,
            wechatUnionId: nil,
            nickname: nickname,
            avatarURL: avatarURL,
            gender: gender,
            birthYear: nil,
            city: city,
            district: nil,
            ntrpLevel: 0,
            ntrpSource: .selfAssessed,
            eloRating: 1200,
            totalMatches: 0,
            wins: 0,
            losses: 0,
            playStyle: nil,
            preferredHand: .right,
            yearsPlaying: nil,
            preferredTimes: [],
            preferredCourtIds: [],
            maxTravelDistance: 10,
            bio: nil,
            isVerified: false,
            reputation: 5.0,
            ntrpConfidence: 0,
            totalRatingsReceived: 0,
            avgSkillRating: 0,
            avgSportsmanship: 0,
            avgPunctuality: 0,
            createdAt: now,
            updatedAt: now,
            lastActiveAt: now
        )
    }
}

// MARK: - Preview Data

extension User {
    static let preview = User(
        id: "preview_user_1",
        wechatOpenId: "wx_preview_123",
        wechatUnionId: nil,
        nickname: "网球爱好者",
        avatarURL: nil,
        gender: .male,
        birthYear: 1990,
        city: "北京",
        district: "朝阳区",
        ntrpLevel: 3.5,
        ntrpSource: .selfAssessed,
        eloRating: 1250,
        totalMatches: 20,
        wins: 12,
        losses: 8,
        playStyle: .baseline,
        preferredHand: .right,
        yearsPlaying: 3,
        preferredTimes: [
            TimeSlot(dayOfWeek: 6, startHour: 9, endHour: 12),
            TimeSlot(dayOfWeek: 7, startHour: 9, endHour: 12)
        ],
        preferredCourtIds: [],
        maxTravelDistance: 15,
        bio: "喜欢打底线，周末常去朝阳公园",
        isVerified: false,
        reputation: 4.8,
        ntrpConfidence: 75,
        totalRatingsReceived: 15,
        avgSkillRating: 4.2,
        avgSportsmanship: 4.8,
        avgPunctuality: 4.7,
        createdAt: Date().addingTimeInterval(-86400 * 30),
        updatedAt: Date(),
        lastActiveAt: Date()
    )
}
