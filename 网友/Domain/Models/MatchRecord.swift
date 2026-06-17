import Foundation

struct MatchRecord: Identifiable, Codable, Equatable {
    let id: String
    let postId: String?

    var players: [MatchPlayer]
    var matchType: MatchType
    var courtId: String?
    var courtName: String?
    var playedAt: Date

    var score: MatchScore?
    var winnerId: String?  // For singles
    var winningTeam: Int?  // For doubles: 1 or 2

    var duration: Int?  // Actual duration in minutes
    var isRanked: Bool

    var verifiedByUserIds: [String]
    var status: RecordStatus

    // Video and Rating
    var videoIds: [String]                  // 关联的录像 ID 列表
    var ratingsSubmitted: [String: Bool]    // userId: 是否已评价

    let createdAt: Date

    // MARK: - Computed Properties

    var isVerified: Bool {
        return status == .verified
    }

    var scoreString: String? {
        guard let score = score else { return nil }
        return score.displayString
    }

    func player(withId userId: String) -> MatchPlayer? {
        return players.first { $0.userId == userId }
    }

    func isWinner(userId: String) -> Bool {
        if matchType == .singles || matchType == .hitting {
            return winnerId == userId
        } else {
            guard let team = player(withId: userId)?.team else { return false }
            return team == winningTeam
        }
    }

    func ratingChange(for userId: String) -> Int? {
        return player(withId: userId)?.ratingChange
    }
}

// MARK: - Match Player

struct MatchPlayer: Codable, Equatable {
    let userId: String
    var nickname: String
    var avatarURL: String?
    var team: Int  // 1 or 2
    var ratingBefore: Int
    var ratingAfter: Int?
    var ratingChange: Int?

    var ratingChangeString: String? {
        guard let change = ratingChange else { return nil }
        if change > 0 {
            return "+\(change)"
        } else if change < 0 {
            return "\(change)"
        } else {
            return "±0"
        }
    }
}

// MARK: - Match Score

struct MatchScore: Codable, Equatable {
    var sets: [SetScore]

    var displayString: String {
        return sets.map { $0.displayString }.joined(separator: " ")
    }

    var team1TotalGames: Int {
        return sets.reduce(0) { $0 + $1.team1Games }
    }

    var team2TotalGames: Int {
        return sets.reduce(0) { $0 + $1.team2Games }
    }

    var team1SetsWon: Int {
        return sets.filter { $0.team1Games > $0.team2Games }.count
    }

    var team2SetsWon: Int {
        return sets.filter { $0.team2Games > $0.team1Games }.count
    }

    var winner: Int? {
        // Best of 3 sets
        if team1SetsWon >= 2 { return 1 }
        if team2SetsWon >= 2 { return 2 }
        return nil
    }
}

// MARK: - Set Score

struct SetScore: Codable, Equatable {
    var team1Games: Int
    var team2Games: Int
    var tiebreak: TiebreakScore?

    var displayString: String {
        if let tb = tiebreak {
            let losingTiebreakPoints = min(tb.team1Points, tb.team2Points)
            return "\(team1Games)-\(team2Games)(\(losingTiebreakPoints))"
        }
        return "\(team1Games)-\(team2Games)"
    }

    var isTiebreak: Bool {
        return tiebreak != nil
    }
}

// MARK: - Tiebreak Score

struct TiebreakScore: Codable, Equatable {
    var team1Points: Int
    var team2Points: Int

    var displayString: String {
        return "\(team1Points)-\(team2Points)"
    }
}

// MARK: - Factory Methods

extension MatchRecord {
    static func create(
        id: String = UUID().uuidString,
        postId: String?,
        players: [MatchPlayer],
        matchType: MatchType,
        courtId: String?,
        courtName: String?,
        playedAt: Date,
        score: MatchScore?,
        duration: Int?,
        isRanked: Bool = true
    ) -> MatchRecord {
        let winnerId: String?
        let winningTeam: Int?

        if let score = score, let winner = score.winner {
            winningTeam = winner
            if matchType == .singles {
                winnerId = players.first { $0.team == winner }?.userId
            } else {
                winnerId = nil
            }
        } else {
            winnerId = nil
            winningTeam = nil
        }

        return MatchRecord(
            id: id,
            postId: postId,
            players: players,
            matchType: matchType,
            courtId: courtId,
            courtName: courtName,
            playedAt: playedAt,
            score: score,
            winnerId: winnerId,
            winningTeam: winningTeam,
            duration: duration,
            isRanked: isRanked,
            verifiedByUserIds: [],
            status: .pending,
            videoIds: [],
            ratingsSubmitted: [:],
            createdAt: Date()
        )
    }
}

// MARK: - Preview Data

extension MatchRecord {
    static let preview = MatchRecord(
        id: "record_1",
        postId: "post_1",
        players: [
            MatchPlayer(
                userId: "user_1",
                nickname: "网球爱好者",
                avatarURL: nil,
                team: 1,
                ratingBefore: 1250,
                ratingAfter: 1275,
                ratingChange: 25
            ),
            MatchPlayer(
                userId: "user_2",
                nickname: "底线高手",
                avatarURL: nil,
                team: 2,
                ratingBefore: 1280,
                ratingAfter: 1255,
                ratingChange: -25
            )
        ],
        matchType: .singles,
        courtId: "court_1",
        courtName: "朝阳公园网球中心",
        playedAt: Date().addingTimeInterval(-86400),
        score: MatchScore(sets: [
            SetScore(team1Games: 6, team2Games: 4, tiebreak: nil),
            SetScore(team1Games: 7, team2Games: 6, tiebreak: TiebreakScore(team1Points: 7, team2Points: 5))
        ]),
        winnerId: "user_1",
        winningTeam: 1,
        duration: 95,
        isRanked: true,
        verifiedByUserIds: ["user_1", "user_2"],
        status: .verified,
        videoIds: ["video_1"],
        ratingsSubmitted: ["user_1": true, "user_2": false],
        createdAt: Date()
    )
}
