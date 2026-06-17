import Foundation
import CoreLocation

struct MatchPost: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let creatorId: String
    var creatorNickname: String  // Denormalized for display
    var creatorAvatarURL: String?
    var creatorNTRP: Double

    // Location
    var courtId: String
    var courtName: String  // Denormalized
    var courtAddress: String
    var latitude: Double
    var longitude: Double

    // Match details
    var matchType: MatchType
    var playDate: Date
    var startTime: Date
    var duration: Int  // minutes

    // Level requirements
    var minLevel: Double
    var maxLevel: Double

    // Capacity
    var spotsTotal: Int
    var spotsFilled: Int

    // Additional info
    var description: String?
    var courtFee: Int?  // Yuan
    var isFeeShared: Bool

    var status: PostStatus
    var participantIds: [String]
    var pendingRequestIds: [String]

    let createdAt: Date
    var updatedAt: Date

    // MARK: - Computed Properties

    var spotsRemaining: Int {
        return max(0, spotsTotal - spotsFilled)
    }

    var isFull: Bool {
        return spotsFilled >= spotsTotal
    }

    var isOpen: Bool {
        return status == .open && !isFull
    }

    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var levelRangeString: String {
        if minLevel == maxLevel {
            return String(format: "%.1f", minLevel)
        }
        return String(format: "%.1f-%.1f", minLevel, maxLevel)
    }

    var dateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")

        let calendar = Calendar.current
        if calendar.isDateInToday(playDate) {
            return "今天"
        } else if calendar.isDateInTomorrow(playDate) {
            return "明天"
        } else {
            formatter.dateFormat = "M月d日 EEEE"
            return formatter.string(from: playDate)
        }
    }

    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let start = formatter.string(from: startTime)

        let endTime = startTime.addingTimeInterval(TimeInterval(duration * 60))
        let end = formatter.string(from: endTime)

        return "\(start)-\(end)"
    }

    var feeString: String? {
        guard let fee = courtFee else { return nil }
        if isFeeShared {
            let perPerson = fee / spotsTotal
            return "¥\(perPerson)/人 (共¥\(fee))"
        }
        return "¥\(fee)"
    }

    var distanceString: String? {
        // This would be calculated based on user's location
        return nil
    }

    // MARK: - User Status Methods

    /// 用户与该约球帖的关系状态
    enum UserStatus {
        case creator           // 发起人
        case participant       // 已参加
        case pending           // 已申请待确认
        case canJoin           // 可以申请参加
        case levelNotMatch     // 水平不符合
        case closed            // 已关闭（满员/已完成/已取消）
    }

    /// 获取当前用户与该帖子的状态
    func userStatus(for userId: String, userLevel: Double) -> UserStatus {
        // 检查是否是发起人
        if creatorId == userId {
            return .creator
        }

        // 检查是否已参加
        if participantIds.contains(userId) {
            return .participant
        }

        // 检查是否已申请
        if pendingRequestIds.contains(userId) {
            return .pending
        }

        // 检查帖子状态
        if status != .open || isFull {
            return .closed
        }

        // 检查水平是否符合
        if userLevel < minLevel || userLevel > maxLevel {
            return .levelNotMatch
        }

        return .canJoin
    }

    /// 检查用户是否是发起人
    func isCreator(_ userId: String) -> Bool {
        return creatorId == userId
    }

    /// 检查用户是否已参加
    func isParticipant(_ userId: String) -> Bool {
        return participantIds.contains(userId)
    }

    /// 检查用户是否已申请
    func isPending(_ userId: String) -> Bool {
        return pendingRequestIds.contains(userId)
    }

    /// 检查用户水平是否符合要求
    func isLevelMatch(_ userLevel: Double) -> Bool {
        return userLevel >= minLevel && userLevel <= maxLevel
    }
}

// MARK: - Factory Methods

extension MatchPost {
    static func create(
        id: String = UUID().uuidString,
        creator: User,
        courtId: String,
        courtName: String,
        courtAddress: String,
        latitude: Double,
        longitude: Double,
        matchType: MatchType,
        playDate: Date,
        startTime: Date,
        duration: Int,
        minLevel: Double,
        maxLevel: Double,
        description: String? = nil,
        courtFee: Int? = nil,
        isFeeShared: Bool = true
    ) -> MatchPost {
        let now = Date()
        return MatchPost(
            id: id,
            creatorId: creator.id,
            creatorNickname: creator.nickname,
            creatorAvatarURL: creator.avatarURL,
            creatorNTRP: creator.ntrpLevel,
            courtId: courtId,
            courtName: courtName,
            courtAddress: courtAddress,
            latitude: latitude,
            longitude: longitude,
            matchType: matchType,
            playDate: playDate,
            startTime: startTime,
            duration: duration,
            minLevel: minLevel,
            maxLevel: maxLevel,
            spotsTotal: matchType.requiredPlayers,
            spotsFilled: 1,  // Creator counts
            description: description,
            courtFee: courtFee,
            isFeeShared: isFeeShared,
            status: .open,
            participantIds: [creator.id],
            pendingRequestIds: [],
            createdAt: now,
            updatedAt: now
        )
    }
}

// MARK: - Preview Data

extension MatchPost {
    static let preview = MatchPost(
        id: "preview_post_1",
        creatorId: "preview_user_1",
        creatorNickname: "网球爱好者",
        creatorAvatarURL: nil,
        creatorNTRP: 3.5,
        courtId: "court_1",
        courtName: "朝阳公园网球中心",
        courtAddress: "北京市朝阳区朝阳公园南路1号",
        latitude: 39.9312,
        longitude: 116.4745,
        matchType: .singles,
        playDate: Date().addingTimeInterval(86400),
        startTime: Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: Date().addingTimeInterval(86400))!,
        duration: 120,
        minLevel: 3.0,
        maxLevel: 4.0,
        spotsTotal: 2,
        spotsFilled: 1,
        description: "周末来打一场友谊赛，水平相近最好",
        courtFee: 200,
        isFeeShared: true,
        status: .open,
        participantIds: ["preview_user_1"],
        pendingRequestIds: [],
        createdAt: Date(),
        updatedAt: Date()
    )

    static let previewList: [MatchPost] = [
        .preview,
        MatchPost(
            id: "preview_post_2",
            creatorId: "preview_user_2",
            creatorNickname: "底线高手",
            creatorAvatarURL: nil,
            creatorNTRP: 4.0,
            courtId: "court_2",
            courtName: "望京网球馆",
            courtAddress: "北京市朝阳区望京西路",
            latitude: 40.0030,
            longitude: 116.4833,
            matchType: .doubles,
            playDate: Date().addingTimeInterval(86400 * 2),
            startTime: Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: Date().addingTimeInterval(86400 * 2))!,
            duration: 90,
            minLevel: 3.5,
            maxLevel: 4.5,
            spotsTotal: 4,
            spotsFilled: 2,
            description: "找两位球友组双打",
            courtFee: 300,
            isFeeShared: true,
            status: .open,
            participantIds: ["preview_user_2", "preview_user_3"],
            pendingRequestIds: [],
            createdAt: Date(),
            updatedAt: Date()
        )
    ]
}
