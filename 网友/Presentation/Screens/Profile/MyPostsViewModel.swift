import SwiftUI

@MainActor
class MyPostsViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var selectedTab: PostTab = .created
    @Published var createdPosts: [MatchPost] = []
    @Published var joinedPosts: [MatchPost] = []
    @Published var historyPosts: [MatchPost] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    let currentUserId: String

    // MARK: - Tab Enum

    enum PostTab: String, CaseIterable {
        case created = "我发起的"
        case joined = "我参与的"
        case history = "历史记录"
    }

    // MARK: - Computed Properties

    var currentPosts: [MatchPost] {
        switch selectedTab {
        case .created:
            return createdPosts
        case .joined:
            return joinedPosts
        case .history:
            return historyPosts
        }
    }

    var isEmpty: Bool {
        currentPosts.isEmpty
    }

    // MARK: - Initialization

    init(currentUserId: String) {
        self.currentUserId = currentUserId
    }

    // MARK: - Methods

    func loadPosts() async {
        isLoading = true
        errorMessage = nil

        do {
            // TODO: 从 Firestore 加载数据
            try await Task.sleep(nanoseconds: 500_000_000)

            // 模拟数据
            createdPosts = MatchPost.previewCreatedList
            joinedPosts = MatchPost.previewJoinedList
            historyPosts = MatchPost.previewHistoryList

            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "加载失败，请重试"
        }
    }

    func refresh() async {
        await loadPosts()
    }

    /// 获取帖子状态显示文本
    func statusText(for post: MatchPost) -> String {
        switch post.status {
        case .open:
            return "招募中"
        case .full:
            return "已满员"
        case .confirmed:
            return "已确认"
        case .completed:
            return "已完成"
        case .cancelled:
            return "已取消"
        }
    }

    /// 获取帖子状态颜色
    func statusColor(for post: MatchPost) -> Color {
        switch post.status {
        case .open:
            return .green
        case .full:
            return .orange
        case .confirmed:
            return .accentColor
        case .completed:
            return .textTertiary
        case .cancelled:
            return .red
        }
    }
}

// MARK: - Preview Data

extension MatchPost {
    static var previewCreatedList: [MatchPost] {
        let now = Date()
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!

        return [
            MatchPost(
                id: "created_1",
                creatorId: "current_user",
                creatorNickname: "我",
                creatorAvatarURL: nil,
                creatorNTRP: 3.5,
                courtId: "court_1",
                courtName: "朝阳公园网球中心",
                courtAddress: "北京市朝阳区",
                latitude: 39.9312,
                longitude: 116.4745,
                matchType: .singles,
                playDate: tomorrow,
                startTime: calendar.date(bySettingHour: 10, minute: 0, second: 0, of: tomorrow)!,
                duration: 120,
                minLevel: 3.0,
                maxLevel: 4.0,
                spotsTotal: 2,
                spotsFilled: 1,
                description: "周末来打一场",
                courtFee: 200,
                isFeeShared: true,
                status: .open,
                participantIds: ["current_user"],
                pendingRequestIds: ["user_2"],
                createdAt: now,
                updatedAt: now
            ),
            MatchPost(
                id: "created_2",
                creatorId: "current_user",
                creatorNickname: "我",
                creatorAvatarURL: nil,
                creatorNTRP: 3.5,
                courtId: "court_2",
                courtName: "望京网球馆",
                courtAddress: "北京市朝阳区望京",
                latitude: 40.0030,
                longitude: 116.4833,
                matchType: .singles,
                playDate: now,
                startTime: calendar.date(bySettingHour: 14, minute: 0, second: 0, of: now)!,
                duration: 120,
                minLevel: 3.5,
                maxLevel: 4.5,
                spotsTotal: 2,
                spotsFilled: 2,
                description: nil,
                courtFee: 300,
                isFeeShared: true,
                status: .confirmed,
                participantIds: ["current_user", "user_3"],
                pendingRequestIds: [],
                createdAt: now.addingTimeInterval(-86400),
                updatedAt: now
            )
        ]
    }

    static var previewJoinedList: [MatchPost] {
        let now = Date()
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 2, to: now)!

        return [
            MatchPost(
                id: "joined_1",
                creatorId: "user_2",
                creatorNickname: "网球爱好者",
                creatorAvatarURL: nil,
                creatorNTRP: 4.0,
                courtId: "court_3",
                courtName: "国家网球中心",
                courtAddress: "北京市朝阳区林萃路",
                latitude: 40.0215,
                longitude: 116.3922,
                matchType: .singles,
                playDate: tomorrow,
                startTime: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow)!,
                duration: 90,
                minLevel: 3.5,
                maxLevel: 4.5,
                spotsTotal: 2,
                spotsFilled: 2,
                description: "早起打球",
                courtFee: 250,
                isFeeShared: true,
                status: .confirmed,
                participantIds: ["user_2", "current_user"],
                pendingRequestIds: [],
                createdAt: now.addingTimeInterval(-172800),
                updatedAt: now
            )
        ]
    }

    static var previewHistoryList: [MatchPost] {
        let now = Date()
        let calendar = Calendar.current
        let lastWeek = calendar.date(byAdding: .day, value: -7, to: now)!

        return [
            MatchPost(
                id: "history_1",
                creatorId: "current_user",
                creatorNickname: "我",
                creatorAvatarURL: nil,
                creatorNTRP: 3.5,
                courtId: "court_1",
                courtName: "朝阳公园网球中心",
                courtAddress: "北京市朝阳区",
                latitude: 39.9312,
                longitude: 116.4745,
                matchType: .singles,
                playDate: lastWeek,
                startTime: calendar.date(bySettingHour: 15, minute: 0, second: 0, of: lastWeek)!,
                duration: 120,
                minLevel: 3.0,
                maxLevel: 4.0,
                spotsTotal: 2,
                spotsFilled: 2,
                description: nil,
                courtFee: 200,
                isFeeShared: true,
                status: .completed,
                participantIds: ["current_user", "user_4"],
                pendingRequestIds: [],
                createdAt: lastWeek.addingTimeInterval(-86400),
                updatedAt: lastWeek
            )
        ]
    }
}
