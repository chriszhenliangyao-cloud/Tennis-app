import Foundation

/// ELO Rating calculation service
/// Based on the standard ELO system with tennis-specific adjustments
struct EloRatingService {

    // MARK: - Constants

    /// Default initial rating for new players
    static let defaultRating = 1200

    /// Minimum rating floor
    static let minimumRating = 100

    /// Number of matches considered as "new player" for K-factor adjustment
    static let newPlayerMatchThreshold = 10

    /// Number of matches for intermediate players
    static let intermediateMatchThreshold = 30

    // MARK: - K Factor

    /// Calculate K-factor based on player experience and rating
    /// Higher K means faster rating changes
    func getKFactor(totalMatches: Int, currentRating: Int) -> Double {
        if totalMatches < Self.newPlayerMatchThreshold {
            return 40  // New players adjust quickly
        } else if totalMatches < Self.intermediateMatchThreshold {
            return 32  // Intermediate
        } else if currentRating < 1400 {
            return 24  // Lower rated established players
        } else {
            return 16  // High rated established players
        }
    }

    // MARK: - Expected Score

    /// Calculate expected score (probability of winning) based on rating difference
    /// Returns a value between 0 and 1
    func expectedScore(playerRating: Int, opponentRating: Int) -> Double {
        let exponent = Double(opponentRating - playerRating) / 400.0
        return 1.0 / (1.0 + pow(10, exponent))
    }

    // MARK: - Rating Calculation

    /// Calculate new rating after a match
    /// - Parameters:
    ///   - currentRating: Player's current ELO rating
    ///   - opponentRating: Opponent's ELO rating
    ///   - actualScore: 1.0 for win, 0.5 for draw, 0.0 for loss
    ///   - totalMatches: Player's total match count
    /// - Returns: Tuple of (newRating, change)
    func calculateNewRating(
        currentRating: Int,
        opponentRating: Int,
        actualScore: Double,
        totalMatches: Int
    ) -> (newRating: Int, change: Int) {
        let expected = expectedScore(playerRating: currentRating, opponentRating: opponentRating)
        let k = getKFactor(totalMatches: totalMatches, currentRating: currentRating)

        let change = Int(round(k * (actualScore - expected)))
        let newRating = max(Self.minimumRating, currentRating + change)

        return (newRating, change)
    }

    // MARK: - Singles Match

    /// Update ratings for a singles match
    /// - Parameters:
    ///   - winner: Winner's player info
    ///   - loser: Loser's player info
    ///   - score: Match score (optional, for dominance calculation)
    /// - Returns: Rating changes for both players
    func updateSinglesRating(
        winner: PlayerRatingInfo,
        loser: PlayerRatingInfo,
        score: MatchScore?
    ) -> (winnerChange: RatingChange, loserChange: RatingChange) {
        // Calculate dominance factor based on score (0.0 - 1.0)
        let dominanceFactor = score.map { calculateDominanceFactor(score: $0) } ?? 0.5

        // Winner's actual score: 0.5 (base for win) + up to 0.5 for dominance
        let winnerActualScore = 0.5 + 0.5 * dominanceFactor
        let loserActualScore = 1.0 - winnerActualScore

        let (_, winnerDelta) = calculateNewRating(
            currentRating: winner.currentRating,
            opponentRating: loser.currentRating,
            actualScore: winnerActualScore,
            totalMatches: winner.totalMatches
        )

        let (_, loserDelta) = calculateNewRating(
            currentRating: loser.currentRating,
            opponentRating: winner.currentRating,
            actualScore: loserActualScore,
            totalMatches: loser.totalMatches
        )

        // Apply new user protection
        let adjustedWinnerDelta = applyNewUserProtection(
            change: winnerDelta,
            totalMatches: winner.totalMatches,
            isWin: true
        )
        let adjustedLoserDelta = applyNewUserProtection(
            change: loserDelta,
            totalMatches: loser.totalMatches,
            isWin: false
        )

        return (
            RatingChange(
                userId: winner.userId,
                oldRating: winner.currentRating,
                newRating: winner.currentRating + adjustedWinnerDelta,
                change: adjustedWinnerDelta
            ),
            RatingChange(
                userId: loser.userId,
                oldRating: loser.currentRating,
                newRating: max(Self.minimumRating, loser.currentRating + adjustedLoserDelta),
                change: adjustedLoserDelta
            )
        )
    }

    // MARK: - Doubles Match

    /// Update ratings for a doubles match
    /// Uses team average rating for calculations
    func updateDoublesRating(
        winningTeam: [PlayerRatingInfo],
        losingTeam: [PlayerRatingInfo],
        score: MatchScore?
    ) -> [RatingChange] {
        let winningTeamAvg = winningTeam.map(\.currentRating).reduce(0, +) / winningTeam.count
        let losingTeamAvg = losingTeam.map(\.currentRating).reduce(0, +) / losingTeam.count

        let dominanceFactor = score.map { calculateDominanceFactor(score: $0) } ?? 0.5

        var changes: [RatingChange] = []

        // Calculate for winning team
        for player in winningTeam {
            let actualScore = 0.5 + 0.5 * dominanceFactor
            let (_, change) = calculateNewRating(
                currentRating: player.currentRating,
                opponentRating: losingTeamAvg,
                actualScore: actualScore,
                totalMatches: player.totalMatches
            )

            let adjustedChange = applyNewUserProtection(
                change: change,
                totalMatches: player.totalMatches,
                isWin: true
            )

            changes.append(RatingChange(
                userId: player.userId,
                oldRating: player.currentRating,
                newRating: player.currentRating + adjustedChange,
                change: adjustedChange
            ))
        }

        // Calculate for losing team
        for player in losingTeam {
            let actualScore = 0.5 - 0.5 * dominanceFactor
            let (_, change) = calculateNewRating(
                currentRating: player.currentRating,
                opponentRating: winningTeamAvg,
                actualScore: actualScore,
                totalMatches: player.totalMatches
            )

            let adjustedChange = applyNewUserProtection(
                change: change,
                totalMatches: player.totalMatches,
                isWin: false
            )

            changes.append(RatingChange(
                userId: player.userId,
                oldRating: player.currentRating,
                newRating: max(Self.minimumRating, player.currentRating + adjustedChange),
                change: adjustedChange
            ))
        }

        return changes
    }

    // MARK: - Helper Methods

    /// Calculate dominance factor based on match score
    /// Returns 0.0 (close match) to 1.0 (dominant win)
    private func calculateDominanceFactor(score: MatchScore) -> Double {
        var totalGamesWon = 0
        var totalGamesLost = 0

        for set in score.sets {
            totalGamesWon += set.team1Games
            totalGamesLost += set.team2Games
        }

        let totalGames = totalGamesWon + totalGamesLost
        guard totalGames > 0 else { return 0.5 }

        // Game ratio: 0.5 = even, 1.0 = complete dominance
        let gameRatio = Double(totalGamesWon) / Double(totalGames)

        // Normalize to 0.0 - 1.0 range
        // 6-0, 6-0 (12:0) -> 1.0
        // 6-4, 6-4 (12:8) -> 0.6
        // 7-6, 7-6 (14:12) -> ~0.54
        return min(1.0, max(0.0, (gameRatio - 0.5) * 2))
    }

    /// Apply new user protection
    /// New users gain more for wins and lose less for losses
    private func applyNewUserProtection(change: Int, totalMatches: Int, isWin: Bool) -> Int {
        let protectionMatches = 5

        guard totalMatches <= protectionMatches else {
            return change
        }

        if isWin {
            return Int(Double(change) * 1.2)  // +20% for wins
        } else {
            return Int(Double(change) * 0.8)  // -20% reduction for losses
        }
    }
}

// MARK: - Supporting Types

struct PlayerRatingInfo {
    let userId: String
    let currentRating: Int
    let totalMatches: Int
}

struct RatingChange: Equatable {
    let userId: String
    let oldRating: Int
    let newRating: Int
    let change: Int

    var changeString: String {
        if change > 0 {
            return "+\(change)"
        } else if change < 0 {
            return "\(change)"
        } else {
            return "±0"
        }
    }
}

// MARK: - NTRP to ELO Conversion

extension EloRatingService {
    /// Convert NTRP level to initial ELO rating
    static func ntrpToElo(_ ntrp: Double) -> Int {
        let mapping: [(ntrp: Double, elo: Int)] = [
            (2.0, 800),
            (2.5, 950),
            (3.0, 1100),
            (3.5, 1250),
            (4.0, 1400),
            (4.5, 1550),
            (5.0, 1700),
            (5.5, 1850)
        ]

        // Linear interpolation
        for i in 0..<(mapping.count - 1) {
            if ntrp >= mapping[i].ntrp && ntrp < mapping[i + 1].ntrp {
                let ratio = (ntrp - mapping[i].ntrp) / (mapping[i + 1].ntrp - mapping[i].ntrp)
                let eloDiff = Double(mapping[i + 1].elo - mapping[i].elo)
                return mapping[i].elo + Int(ratio * eloDiff)
            }
        }

        return ntrp <= 2.0 ? 800 : 1850
    }

    /// Convert ELO rating to approximate NTRP level
    static func eloToNTRP(_ elo: Int) -> Double {
        let mapping: [(elo: Int, ntrp: Double)] = [
            (800, 2.0),
            (950, 2.5),
            (1100, 3.0),
            (1250, 3.5),
            (1400, 4.0),
            (1550, 4.5),
            (1700, 5.0),
            (1850, 5.5)
        ]

        for i in 0..<(mapping.count - 1) {
            if elo >= mapping[i].elo && elo < mapping[i + 1].elo {
                let ratio = Double(elo - mapping[i].elo) / Double(mapping[i + 1].elo - mapping[i].elo)
                let ntrpDiff = mapping[i + 1].ntrp - mapping[i].ntrp
                let result = mapping[i].ntrp + ratio * ntrpDiff
                // Round to nearest 0.5
                return (result * 2).rounded() / 2
            }
        }

        return elo <= 800 ? 2.0 : 5.5
    }
}
