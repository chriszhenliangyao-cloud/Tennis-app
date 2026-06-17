import SwiftUI

/// 球局状态
enum MatchSessionStatus {
    case upcoming       // 待开始
    case inProgress     // 进行中
    case completed      // 已完成
    case needsAction    // 待处理（需要记录比分/评价）

    var displayName: String {
        switch self {
        case .upcoming: return "待开始"
        case .inProgress: return "进行中"
        case .completed: return "已完成"
        case .needsAction: return "待记录"
        }
    }

    var color: Color {
        switch self {
        case .upcoming: return .orange
        case .inProgress: return .red
        case .completed: return .green
        case .needsAction: return .blue
        }
    }

    var icon: String {
        switch self {
        case .upcoming: return "clock"
        case .inProgress: return "circle.fill"
        case .completed: return "checkmark.circle.fill"
        case .needsAction: return "exclamationmark.circle.fill"
        }
    }
}

/// 球局卡片数据
struct MatchSession: Identifiable, Hashable {
    let id: String
    let matchPost: MatchPost
    let opponent: ChatUser
    var status: MatchSessionStatus
    var score: String?
    var hasVideo: Bool
    var matchRecord: MatchRecord?

    // MARK: - Computed Properties for convenience

    var opponentId: String { opponent.id }
    var opponentName: String { opponent.nickname }
    var opponentLevel: Double { opponent.ntrpLevel }
    var courtName: String { matchPost.courtName }
    var matchType: MatchType { matchPost.matchType }

    var formattedDate: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        if calendar.isDateInToday(matchPost.playDate) {
            return "今天"
        } else if calendar.isDateInYesterday(matchPost.playDate) {
            return "昨天"
        } else if calendar.isDateInTomorrow(matchPost.playDate) {
            return "明天"
        } else {
            formatter.dateFormat = "M月d日"
            return formatter.string(from: matchPost.playDate)
        }
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let start = formatter.string(from: matchPost.startTime)
        let endTimeDate = matchPost.startTime.addingTimeInterval(TimeInterval(matchPost.duration * 60))
        let end = formatter.string(from: endTimeDate)
        return "\(start) - \(end)"
    }

    // MARK: - Hashable

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: MatchSession, rhs: MatchSession) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Preview Data

extension MatchSession {
    static var previewInProgress: MatchSession {
        MatchSession(
            id: "session_1",
            matchPost: .preview,
            opponent: .preview1,
            status: .inProgress,
            score: nil,
            hasVideo: false,
            matchRecord: nil
        )
    }

    static var previewCompleted: MatchSession {
        MatchSession(
            id: "session_2",
            matchPost: .preview,
            opponent: .preview2,
            status: .completed,
            score: "6-4, 7-5",
            hasVideo: true,
            matchRecord: .preview
        )
    }

    static var previewUpcoming: MatchSession {
        MatchSession(
            id: "session_3",
            matchPost: .preview,
            opponent: .preview1,
            status: .upcoming,
            score: nil,
            hasVideo: false,
            matchRecord: nil
        )
    }

    static var previewNeedsAction: MatchSession {
        MatchSession(
            id: "session_4",
            matchPost: .preview,
            opponent: .preview2,
            status: .needsAction,
            score: nil,
            hasVideo: false,
            matchRecord: nil
        )
    }
}

/// 球局卡片组件
struct MatchSessionCard: View {
    let session: MatchSession
    let onRecordVideo: (() -> Void)?
    let onEndMatch: (() -> Void)?
    let onTap: () -> Void

    init(
        session: MatchSession,
        onRecordVideo: (() -> Void)? = nil,
        onEndMatch: (() -> Void)? = nil,
        onTap: @escaping () -> Void
    ) {
        self.session = session
        self.onRecordVideo = onRecordVideo
        self.onEndMatch = onEndMatch
        self.onTap = onTap
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // 状态和时间
                HStack {
                    MatchStatusBadge(status: session.status)

                    Spacer()

                    Text(timeString)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }

                // 球场信息
                Text(session.matchPost.courtName)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)

                // 对手信息和比赛类型
                HStack {
                    Text(session.matchPost.matchType.displayName)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)

                    Text("vs")
                        .font(.subheadline)
                        .foregroundColor(.textTertiary)

                    Text(session.opponent.nickname)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)

                    NTRPBadge(level: session.opponent.ntrpLevel, size: .small)

                    Spacer()

                    // 比分或录像标识
                    if let score = session.score {
                        Text(score)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.textPrimary)
                    }

                    if session.hasVideo {
                        Image(systemName: "video.fill")
                            .font(.caption)
                            .foregroundColor(.accentColor)
                    }
                }

                // 进行中状态显示操作按钮
                if session.status == .inProgress, onRecordVideo != nil || onEndMatch != nil {
                    HStack(spacing: 12) {
                        if let onRecordVideo = onRecordVideo {
                            Button {
                                onRecordVideo()
                            } label: {
                                Label("录像", systemImage: "video")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Color.accentColor)
                                    .cornerRadius(8)
                            }
                        }

                        if let onEndMatch = onEndMatch {
                            Button {
                                onEndMatch()
                            } label: {
                                Label("结束球局", systemImage: "flag.checkered")
                                    .font(.subheadline)
                                    .foregroundColor(.accentColor)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Color.accentColor.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }

                        Spacer()
                    }
                    .padding(.top, 4)
                }
            }
            .padding()
            .background(Color.backgroundSecondary)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    private var timeString: String {
        let formatter = DateFormatter()

        switch session.status {
        case .upcoming, .inProgress:
            formatter.dateFormat = "HH:mm"
            let startTime = formatter.string(from: session.matchPost.startTime)
            let endTimeDate = session.matchPost.startTime.addingTimeInterval(TimeInterval(session.matchPost.duration * 60))
            let endTime = formatter.string(from: endTimeDate)
            return "\(startTime)-\(endTime)"

        case .completed, .needsAction:
            let calendar = Calendar.current
            if calendar.isDateInToday(session.matchPost.playDate) {
                return "今天"
            } else if calendar.isDateInYesterday(session.matchPost.playDate) {
                return "昨天"
            } else {
                formatter.dateFormat = "M月d日"
                return formatter.string(from: session.matchPost.playDate)
            }
        }
    }
}

/// 状态徽章
struct MatchStatusBadge: View {
    let status: MatchSessionStatus

    var body: some View {
        HStack(spacing: 4) {
            if status == .inProgress {
                Circle()
                    .fill(status.color)
                    .frame(width: 8, height: 8)
            } else {
                Image(systemName: status.icon)
                    .font(.caption)
            }

            Text(status.displayName)
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundColor(status.color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(status.color.opacity(0.1))
        .cornerRadius(4)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        // 进行中
        MatchSessionCard(
            session: MatchSession(
                id: "1",
                matchPost: .preview,
                opponent: .preview1,
                status: .inProgress,
                score: nil,
                hasVideo: false,
                matchRecord: nil
            ),
            onRecordVideo: { print("Record video") },
            onEndMatch: { print("End match") },
            onTap: { print("Tap") }
        )

        // 待开始
        MatchSessionCard(
            session: MatchSession(
                id: "2",
                matchPost: .preview,
                opponent: .preview2,
                status: .upcoming,
                score: nil,
                hasVideo: false,
                matchRecord: nil
            ),
            onTap: { print("Tap") }
        )

        // 已完成
        MatchSessionCard(
            session: MatchSession(
                id: "3",
                matchPost: .preview,
                opponent: .preview1,
                status: .completed,
                score: "6-4, 7-5",
                hasVideo: true,
                matchRecord: nil
            ),
            onTap: { print("Tap") }
        )

        // 待记录
        MatchSessionCard(
            session: MatchSession(
                id: "4",
                matchPost: .preview,
                opponent: .preview2,
                status: .needsAction,
                score: nil,
                hasVideo: false,
                matchRecord: nil
            ),
            onTap: { print("Tap") }
        )
    }
    .padding()
}
