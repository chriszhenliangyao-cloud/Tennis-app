import SwiftUI

@MainActor
class MatchesViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var sessions: [MatchSession] = []
    @Published var isLoading = false
    @Published var selectedFilter: SessionFilter = .all

    enum SessionFilter: String, CaseIterable {
        case inProgress = "进行中"
        case all = "全部"

        var displayName: String { rawValue }
    }

    // MARK: - Computed Properties

    var filteredSessions: [MatchSession] {
        switch selectedFilter {
        case .inProgress:
            return sessions.filter { $0.status == .inProgress || $0.status == .needsAction }
        case .all:
            return sessions
        }
    }

    var inProgressCount: Int {
        sessions.filter { $0.status == .inProgress || $0.status == .needsAction }.count
    }

    var groupedSessions: [(String, [MatchSession])] {
        let calendar = Calendar.current
        var groups: [String: [MatchSession]] = [:]

        for session in filteredSessions {
            let key: String
            if calendar.isDateInToday(session.matchPost.playDate) {
                key = "今天"
            } else if calendar.isDateInTomorrow(session.matchPost.playDate) {
                key = "明天"
            } else if calendar.isDateInYesterday(session.matchPost.playDate) {
                key = "昨天"
            } else if session.status == .completed || session.status == .needsAction {
                key = "已完成"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "M月d日"
                key = formatter.string(from: session.matchPost.playDate)
            }

            if groups[key] == nil {
                groups[key] = []
            }
            groups[key]?.append(session)
        }

        // 排序：今天 > 明天 > 其他日期 > 已完成
        let order = ["今天", "明天", "昨天", "已完成"]
        return groups.sorted { a, b in
            let aIndex = order.firstIndex(of: a.key) ?? 100
            let bIndex = order.firstIndex(of: b.key) ?? 100
            if aIndex != 100 || bIndex != 100 {
                return aIndex < bIndex
            }
            return a.key < b.key
        }
    }

    // MARK: - Load Data

    func loadSessions() async {
        isLoading = true

        // TODO: 从 Firestore 加载数据
        try? await Task.sleep(nanoseconds: 500_000_000)

        // 模拟数据
        sessions = MatchSession.previewList

        isLoading = false
    }

    func refresh() async {
        await loadSessions()
    }

    // MARK: - Actions

    func startRecording(for session: MatchSession) {
        // TODO: 打开录像页面
    }

    func endMatch(for session: MatchSession) {
        // TODO: 打开结束球局页面
    }
}

// MARK: - Preview Data

extension MatchSession {
    static var previewList: [MatchSession] {
        let now = Date()
        let calendar = Calendar.current

        // 今天进行中
        let todayPost = MatchPost(
            id: "post_today",
            creatorId: "user_1",
            creatorNickname: "网球爱好者",
            creatorAvatarURL: nil,
            creatorNTRP: 3.5,
            courtId: "court_1",
            courtName: "朝阳公园网球中心",
            courtAddress: "北京市朝阳区",
            latitude: 39.9312,
            longitude: 116.4745,
            matchType: .singles,
            playDate: now,
            startTime: calendar.date(bySettingHour: 14, minute: 0, second: 0, of: now)!,
            duration: 120,
            minLevel: 3.0,
            maxLevel: 4.0,
            spotsTotal: 2,
            spotsFilled: 2,
            description: nil,
            courtFee: 200,
            isFeeShared: true,
            status: .confirmed,
            participantIds: ["user_1", "user_2"],
            pendingRequestIds: [],
            createdAt: now.addingTimeInterval(-86400),
            updatedAt: now
        )

        // 明天待开始
        let tomorrowDate = calendar.date(byAdding: .day, value: 1, to: now)!
        let tomorrowPost = MatchPost(
            id: "post_tomorrow",
            creatorId: "user_1",
            creatorNickname: "网球爱好者",
            creatorAvatarURL: nil,
            creatorNTRP: 3.5,
            courtId: "court_2",
            courtName: "望京网球馆",
            courtAddress: "北京市朝阳区望京",
            latitude: 40.0030,
            longitude: 116.4833,
            matchType: .singles,
            playDate: tomorrowDate,
            startTime: calendar.date(bySettingHour: 10, minute: 0, second: 0, of: tomorrowDate)!,
            duration: 120,
            minLevel: 3.5,
            maxLevel: 4.5,
            spotsTotal: 2,
            spotsFilled: 2,
            description: nil,
            courtFee: 300,
            isFeeShared: true,
            status: .confirmed,
            participantIds: ["user_1", "user_3"],
            pendingRequestIds: [],
            createdAt: now.addingTimeInterval(-172800),
            updatedAt: now
        )

        // 已完成
        let completedDate = calendar.date(byAdding: .day, value: -2, to: now)!
        let completedPost = MatchPost(
            id: "post_completed",
            creatorId: "user_1",
            creatorNickname: "网球爱好者",
            creatorAvatarURL: nil,
            creatorNTRP: 3.5,
            courtId: "court_3",
            courtName: "国家网球中心",
            courtAddress: "北京市朝阳区林萃路",
            latitude: 40.0215,
            longitude: 116.3922,
            matchType: .singles,
            playDate: completedDate,
            startTime: calendar.date(bySettingHour: 16, minute: 0, second: 0, of: completedDate)!,
            duration: 120,
            minLevel: 3.0,
            maxLevel: 4.0,
            spotsTotal: 2,
            spotsFilled: 2,
            description: nil,
            courtFee: 250,
            isFeeShared: true,
            status: .completed,
            participantIds: ["user_1", "user_4"],
            pendingRequestIds: [],
            createdAt: now.addingTimeInterval(-259200),
            updatedAt: now
        )

        return [
            MatchSession(
                id: "session_1",
                matchPost: todayPost,
                opponent: .preview1,
                status: .inProgress,
                score: nil,
                hasVideo: false,
                matchRecord: nil
            ),
            MatchSession(
                id: "session_2",
                matchPost: tomorrowPost,
                opponent: .preview2,
                status: .upcoming,
                score: nil,
                hasVideo: false,
                matchRecord: nil
            ),
            MatchSession(
                id: "session_3",
                matchPost: completedPost,
                opponent: .preview1,
                status: .completed,
                score: "6-4, 7-5",
                hasVideo: true,
                matchRecord: .preview
            )
        ]
    }
}
