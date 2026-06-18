import SwiftUI

@MainActor
class MatchHistoryViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var records: [MatchRecord] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    let currentUserId: String

    // MARK: - Computed Properties

    /// 按月份分组的比赛记录
    var groupedRecords: [(String, [MatchRecord])] {
        let calendar = Calendar.current
        var groups: [String: [MatchRecord]] = [:]

        for record in records {
            let components = calendar.dateComponents([.year, .month], from: record.playedAt)
            let now = Date()
            let nowComponents = calendar.dateComponents([.year, .month], from: now)

            let key: String
            if components.year == nowComponents.year && components.month == nowComponents.month {
                key = "本月"
            } else if let date = calendar.date(from: components) {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy年M月"
                key = formatter.string(from: date)
            } else {
                key = "未知"
            }

            if groups[key] == nil {
                groups[key] = []
            }
            groups[key]?.append(record)
        }

        // 按时间倒序排列
        return groups.sorted { a, b in
            if a.key == "本月" { return true }
            if b.key == "本月" { return false }
            return a.key > b.key
        }
    }

    /// 总比赛数
    var totalMatches: Int {
        records.count
    }

    /// 胜场数
    var totalWins: Int {
        records.filter { isWinner(in: $0) == true }.count
    }

    /// 胜率
    var winRate: Double {
        guard totalMatches > 0 else { return 0 }
        return Double(totalWins) / Double(totalMatches)
    }

    // MARK: - Initialization

    init(currentUserId: String) {
        self.currentUserId = currentUserId
    }

    // MARK: - Methods

    func loadRecords() async {
        isLoading = true
        errorMessage = nil

        do {
            // TODO: 从 Firestore 加载数据
            try await Task.sleep(nanoseconds: 500_000_000)

            // 模拟数据
            records = MatchRecord.previewList

            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "加载失败，请重试"
        }
    }

    func refresh() async {
        await loadRecords()
    }

    /// 判断当前用户在指定比赛中是否获胜
    func isWinner(in record: MatchRecord) -> Bool? {
        record.isWinner(userId: currentUserId)
    }

    /// 获取当前用户在指定比赛中的 ELO 变化
    func eloChange(in record: MatchRecord) -> Int? {
        record.ratingChange(for: currentUserId)
    }
}

// MARK: - Preview Data

extension MatchRecord {
    static var previewList: [MatchRecord] {
        [
            MatchRecord(
                id: "record_1",
                postId: "post_1",
                players: [
                    MatchPlayer(userId: "current_user", nickname: "我", avatarURL: nil, team: 1, ratingBefore: 1250, ratingAfter: 1275, ratingChange: 25),
                    MatchPlayer(userId: "user_2", nickname: "网球爱好者", avatarURL: nil, team: 2, ratingBefore: 1280, ratingAfter: 1255, ratingChange: -25)
                ],
                matchType: .singles,
                courtId: "court_1",
                courtName: "朝阳公园网球中心",
                playedAt: Date().addingTimeInterval(-86400),
                score: MatchScore(sets: [
                    SetScore(team1Games: 6, team2Games: 4, tiebreak: nil),
                    SetScore(team1Games: 7, team2Games: 5, tiebreak: nil)
                ]),
                winnerId: "current_user",
                winningTeam: 1,
                duration: 95,
                isRanked: true,
                verifiedByUserIds: ["current_user", "user_2"],
                status: .verified,
                videoIds: ["video_1"],
                ratingsSubmitted: ["current_user": true, "user_2": true],
                createdAt: Date().addingTimeInterval(-86400)
            ),
            MatchRecord(
                id: "record_2",
                postId: "post_2",
                players: [
                    MatchPlayer(userId: "current_user", nickname: "我", avatarURL: nil, team: 1, ratingBefore: 1275, ratingAfter: 1257, ratingChange: -18),
                    MatchPlayer(userId: "user_3", nickname: "底线高手", avatarURL: nil, team: 2, ratingBefore: 1400, ratingAfter: 1418, ratingChange: 18)
                ],
                matchType: .singles,
                courtId: "court_2",
                courtName: "望京网球馆",
                playedAt: Date().addingTimeInterval(-172800),
                score: MatchScore(sets: [
                    SetScore(team1Games: 4, team2Games: 6, tiebreak: nil),
                    SetScore(team1Games: 3, team2Games: 6, tiebreak: nil)
                ]),
                winnerId: "user_3",
                winningTeam: 2,
                duration: 80,
                isRanked: true,
                verifiedByUserIds: ["current_user", "user_3"],
                status: .verified,
                videoIds: [],
                ratingsSubmitted: ["current_user": true, "user_3": true],
                createdAt: Date().addingTimeInterval(-172800)
            ),
            MatchRecord(
                id: "record_3",
                postId: "post_3",
                players: [
                    MatchPlayer(userId: "current_user", nickname: "我", avatarURL: nil, team: 1, ratingBefore: 1257, ratingAfter: 1279, ratingChange: 22),
                    MatchPlayer(userId: "user_4", nickname: "快乐网球", avatarURL: nil, team: 2, ratingBefore: 1230, ratingAfter: 1208, ratingChange: -22)
                ],
                matchType: .singles,
                courtId: "court_3",
                courtName: "国家网球中心",
                playedAt: Date().addingTimeInterval(-432000),
                score: MatchScore(sets: [
                    SetScore(team1Games: 6, team2Games: 3, tiebreak: nil),
                    SetScore(team1Games: 6, team2Games: 2, tiebreak: nil)
                ]),
                winnerId: "current_user",
                winningTeam: 1,
                duration: 65,
                isRanked: true,
                verifiedByUserIds: ["current_user", "user_4"],
                status: .verified,
                videoIds: [],
                ratingsSubmitted: ["current_user": true, "user_4": false],
                createdAt: Date().addingTimeInterval(-432000)
            )
        ]
    }
}
