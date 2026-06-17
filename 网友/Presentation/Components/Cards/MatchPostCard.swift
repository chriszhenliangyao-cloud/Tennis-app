import SwiftUI

struct MatchPostCard: View {
    let post: MatchPost
    var currentUserId: String?

    // 用户与该帖子的关系
    private var userRelation: UserRelation {
        guard let userId = currentUserId else { return .none }
        if post.creatorId == userId { return .creator }
        if post.participantIds.contains(userId) { return .participant }
        if post.pendingRequestIds.contains(userId) { return .pending }
        return .none
    }

    private enum UserRelation {
        case creator      // 我发起的
        case participant  // 已参加
        case pending      // 待确认
        case none         // 无关系
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header: Creator info + Status
            HStack {
                // Avatar placeholder
                Circle()
                    .fill(Color.accentColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(String(post.creatorNickname.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.accentColor)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(post.creatorNickname)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)

                        // 用户关系角标
                        userRelationBadge
                    }

                    HStack(spacing: 4) {
                        NTRPBadge(level: post.creatorNTRP, size: .small)
                        Text(post.matchType.displayName)
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                }

                Spacer()

                StatusBadge(status: post.status)
            }

                // Location
                HStack(spacing: 6) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundColor(.red)
                    Text(post.courtName)
                        .font(.subheadline)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)
                }

                // Date & Time
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .foregroundColor(.accentColor)
                        Text(post.dateString)
                            .font(.subheadline)
                            .foregroundColor(.textPrimary)
                    }

                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .foregroundColor(.accentColor)
                        Text(post.timeString)
                            .font(.subheadline)
                            .foregroundColor(.textPrimary)
                    }
                }

                // Footer: Level requirement + Spots
                HStack {
                    LevelRangeBadge(minLevel: post.minLevel, maxLevel: post.maxLevel)

                    Spacer()

                    // Spots remaining
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.caption)
                        Text("\(post.spotsFilled)/\(post.spotsTotal)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(post.isFull ? .orange : .accentColor)
                }

                // Fee if present
                if let feeString = post.feeString {
                    HStack(spacing: 4) {
                        Image(systemName: "yensign.circle")
                            .font(.caption)
                        Text(feeString)
                            .font(.caption)
                    }
                    .foregroundColor(.textSecondary)
                }
            }
            .padding(16)
            .background(Color.backgroundSecondary)
            .cornerRadius(16)
    }

    // 用户关系角标视图
    @ViewBuilder
    private var userRelationBadge: some View {
        switch userRelation {
        case .creator:
            UserRelationBadgeView(text: "我发起", color: .blue)
        case .participant:
            UserRelationBadgeView(text: "已参加", color: .green)
        case .pending:
            UserRelationBadgeView(text: "待确认", color: .orange)
        case .none:
            EmptyView()
        }
    }
}

// MARK: - User Relation Badge

struct UserRelationBadgeView: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .cornerRadius(4)
    }
}

struct StatusBadge: View {
    let status: PostStatus

    var body: some View {
        Text(status.displayName)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(statusColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.15))
            .cornerRadius(6)
    }

    private var statusColor: Color {
        switch status {
        case .open: return .green
        case .full: return .orange
        case .confirmed: return .blue
        case .completed: return .gray
        case .cancelled: return .red
        }
    }
}

// MARK: - Preview

#Preview("Match Post Card") {
    ScrollView {
        VStack(spacing: 16) {
            // 普通卡片
            MatchPostCard(post: .preview, currentUserId: nil)

            // 发起人视角
            MatchPostCard(post: .preview, currentUserId: "preview_user_1")

            // 参与者视角
            MatchPostCard(post: MatchPost.previewList[1], currentUserId: "preview_user_3")
        }
        .padding()
    }
}
