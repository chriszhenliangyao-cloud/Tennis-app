import Foundation

// MARK: - Gender
enum Gender: String, Codable, CaseIterable {
    case male = "male"
    case female = "female"
    case other = "other"

    var displayName: String {
        switch self {
        case .male: return "男"
        case .female: return "女"
        case .other: return "其他"
        }
    }
}

// MARK: - Hand Preference
enum Hand: String, Codable, CaseIterable {
    case right = "right"
    case left = "left"
    case ambidextrous = "ambidextrous"

    var displayName: String {
        switch self {
        case .right: return "右手"
        case .left: return "左手"
        case .ambidextrous: return "双手"
        }
    }
}

// MARK: - Play Style
enum PlayStyle: String, Codable, CaseIterable {
    case baseline = "baseline"
    case serveVolley = "serve_volley"
    case allCourt = "all_court"
    case defensive = "defensive"

    var displayName: String {
        switch self {
        case .baseline: return "底线型"
        case .serveVolley: return "发球上网型"
        case .allCourt: return "全场型"
        case .defensive: return "防守型"
        }
    }
}

// MARK: - NTRP Source
enum NTRPSource: String, Codable {
    case selfAssessed = "self_assessed"
    case calculated = "calculated"
    case verified = "verified"

    var displayName: String {
        switch self {
        case .selfAssessed: return "自评"
        case .calculated: return "系统计算"
        case .verified: return "已认证"
        }
    }
}

// MARK: - Match Type
enum MatchType: String, Codable, CaseIterable {
    case singles = "singles"
    case doubles = "doubles"
    case mixed = "mixed"
    case practice = "practice"
    case hitting = "hitting"

    var displayName: String {
        switch self {
        case .singles: return "单打"
        case .doubles: return "双打"
        case .mixed: return "混双"
        case .practice: return "练习"
        case .hitting: return "对打"
        }
    }

    var requiredPlayers: Int {
        switch self {
        case .singles: return 2
        case .doubles, .mixed: return 4
        case .practice, .hitting: return 2
        }
    }
}

// MARK: - Post Status
enum PostStatus: String, Codable {
    case open = "open"
    case full = "full"
    case confirmed = "confirmed"
    case completed = "completed"
    case cancelled = "cancelled"

    var displayName: String {
        switch self {
        case .open: return "招募中"
        case .full: return "已满员"
        case .confirmed: return "已确认"
        case .completed: return "已完成"
        case .cancelled: return "已取消"
        }
    }

    var isActive: Bool {
        switch self {
        case .open, .full, .confirmed:
            return true
        case .completed, .cancelled:
            return false
        }
    }
}

// MARK: - Surface Type
enum SurfaceType: String, Codable, CaseIterable {
    case hard = "hard"
    case clay = "clay"
    case grass = "grass"
    case carpet = "carpet"
    case synthetic = "synthetic"

    var displayName: String {
        switch self {
        case .hard: return "硬地"
        case .clay: return "红土"
        case .grass: return "草地"
        case .carpet: return "地毯"
        case .synthetic: return "合成材料"
        }
    }
}

// MARK: - Record Status
enum RecordStatus: String, Codable {
    case pending = "pending"
    case verified = "verified"
    case disputed = "disputed"

    var displayName: String {
        switch self {
        case .pending: return "待确认"
        case .verified: return "已确认"
        case .disputed: return "有争议"
        }
    }
}

// MARK: - Time Slot
struct TimeSlot: Codable, Equatable, Hashable {
    let dayOfWeek: Int  // 1-7, Monday-Sunday
    let startHour: Int  // 0-23
    let endHour: Int    // 0-23

    var dayName: String {
        let days = ["", "周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        return days[dayOfWeek]
    }

    var timeRange: String {
        return String(format: "%02d:00-%02d:00", startHour, endHour)
    }
}

// MARK: - Auth State
enum AuthState {
    case unknown
    case unauthenticated
    case needsOnboarding
    case authenticated
}

// MARK: - Court Type
enum CourtType: String, Codable, CaseIterable {
    case publicCourt = "public"
    case club = "club"
    case privateCourt = "private"

    var displayName: String {
        switch self {
        case .publicCourt: return "公共"
        case .club: return "俱乐部"
        case .privateCourt: return "私人"
        }
    }
}

// MARK: - Court Amenity
enum CourtAmenity: String, Codable, CaseIterable {
    case indoor = "indoor"
    case outdoor = "outdoor"
    case lights = "lights"
    case parking = "parking"
    case shower = "shower"
    case locker = "locker"
    case airConditioning = "air_conditioning"
    case equipment = "equipment"

    var displayName: String {
        switch self {
        case .indoor: return "室内"
        case .outdoor: return "室外"
        case .lights: return "灯光"
        case .parking: return "停车"
        case .shower: return "淋浴"
        case .locker: return "储物柜"
        case .airConditioning: return "空调"
        case .equipment: return "器材租借"
        }
    }

    var icon: String {
        switch self {
        case .indoor: return "building.2"
        case .outdoor: return "sun.max"
        case .lights: return "lightbulb"
        case .parking: return "car"
        case .shower: return "shower"
        case .locker: return "lock"
        case .airConditioning: return "snowflake"
        case .equipment: return "tennisball"
        }
    }
}
