import SwiftUI

/// 比赛记录行组件
struct MatchRecordRow: View {
    let record: MatchRecord
    let currentUserId: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // 日期和球场
                HStack {
                    Text(formattedDate)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)

                    Text("·")
                        .foregroundColor(.textTertiary)

                    Text(record.courtName ?? "未知球场")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                        .lineLimit(1)

                    Spacer()

                    // 是否有录像
                    if !record.videoIds.isEmpty {
                        Image(systemName: "video.fill")
                            .font(.caption)
                            .foregroundColor(.accentColor)
                    }
                }

                // 对手信息
                HStack {
                    Text("vs")
                        .font(.subheadline)
                        .foregroundColor(.textTertiary)

                    Text(opponentName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)

                    if let level = opponentLevel {
                        NTRPBadge(level: level, size: .small)
                    }

                    Spacer()
                }

                // 比分和结果
                HStack {
                    // 比分
                    if let scoreString = record.scoreString {
                        Text(scoreString)
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                    } else {
                        Text("无比分")
                            .font(.subheadline)
                            .foregroundColor(.textTertiary)
                    }

                    Spacer()

                    // 胜负和 ELO 变化
                    HStack(spacing: 8) {
                        // 胜负标记
                        if let isWinner = isCurrentUserWinner {
                            Text(isWinner ? "胜" : "负")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(isWinner ? .green : .red)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(isWinner ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                                .cornerRadius(4)
                        }

                        // ELO 变化
                        if let change = eloChange {
                            Text(change > 0 ? "+\(change)" : "\(change)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(change >= 0 ? .green : .red)
                        }
                    }
                }
            }
            .padding()
            .background(Color.backgroundSecondary)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Computed Properties

    private var formattedDate: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        if calendar.isDateInToday(record.playedAt) {
            return "今天"
        } else if calendar.isDateInYesterday(record.playedAt) {
            return "昨天"
        } else {
            formatter.dateFormat = "M月d日"
            return formatter.string(from: record.playedAt)
        }
    }

    private var opponent: MatchPlayer? {
        record.players.first { $0.userId != currentUserId }
    }

    private var opponentName: String {
        opponent?.nickname ?? "对手"
    }

    private var opponentLevel: Double? {
        // 从 ELO 反推 NTRP（简化处理）
        if let rating = opponent?.ratingBefore {
            return EloRatingService.eloToNTRP(rating)
        }
        return nil
    }

    private var isCurrentUserWinner: Bool? {
        if record.matchType == .singles || record.matchType == .hitting {
            if let winnerId = record.winnerId {
                return winnerId == currentUserId
            }
        } else {
            if let winningTeam = record.winningTeam,
               let player = record.player(withId: currentUserId) {
                return player.team == winningTeam
            }
        }
        return nil
    }

    private var eloChange: Int? {
        record.ratingChange(for: currentUserId)
    }
}

/// 比赛记录简洁行（用于列表预览）
struct MatchRecordCompactRow: View {
    let date: Date
    let opponentName: String
    let score: String?
    let isWinner: Bool?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(formattedDate)
                    .font(.caption)
                    .foregroundColor(.textTertiary)

                Text("vs \(opponentName)")
                    .font(.subheadline)
                    .foregroundColor(.textPrimary)
            }

            Spacer()

            if let score = score {
                Text(score)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }

            if let isWinner = isWinner {
                Text(isWinner ? "胜" : "负")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isWinner ? .green : .red)
            }
        }
        .padding(.vertical, 8)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        MatchRecordRow(
            record: .preview,
            currentUserId: "user_1",
            onTap: { print("Tap") }
        )

        // 简洁版
        MatchRecordCompactRow(
            date: Date(),
            opponentName: "网球爱好者",
            score: "6-4, 7-5",
            isWinner: true
        )
        .padding(.horizontal)
    }
    .padding()
}
