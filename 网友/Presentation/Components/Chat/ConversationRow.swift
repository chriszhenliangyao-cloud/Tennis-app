import SwiftUI

struct ConversationRow: View {
    let conversation: Conversation
    let currentUserId: String

    private var otherUser: ChatUser? {
        conversation.otherParticipant(currentUserId: currentUserId)
    }

    var body: some View {
        HStack(spacing: 12) {
            // 头像 + 在线状态
            ZStack(alignment: .bottomTrailing) {
                // 头像
                Circle()
                    .fill(Color.accentColor.opacity(0.2))
                    .frame(width: 52, height: 52)
                    .overlay(
                        Text(String(otherUser?.nickname.prefix(1) ?? "?"))
                            .font(.title3)
                            .fontWeight(.medium)
                            .foregroundColor(.accentColor)
                    )

                // 在线状态指示器
                if otherUser?.isOnline == true {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 14, height: 14)
                        .overlay(
                            Circle()
                                .stroke(Color.backgroundPrimary, lineWidth: 2)
                        )
                }
            }

            // 内容
            VStack(alignment: .leading, spacing: 4) {
                // 昵称 + NTRP
                HStack(spacing: 6) {
                    Text(otherUser?.nickname ?? "未知用户")
                        .font(.subheadline)
                        .fontWeight(conversation.unreadCount > 0 ? .semibold : .medium)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)

                    if let ntrp = otherUser?.ntrpDisplayString {
                        Text(ntrp)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.accentColor)
                            .cornerRadius(4)
                    }
                }

                // 最后消息预览
                Text(conversation.lastMessagePreview)
                    .font(.subheadline)
                    .foregroundColor(conversation.unreadCount > 0 ? .textPrimary : .textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            // 时间 + 未读数
            VStack(alignment: .trailing, spacing: 6) {
                Text(conversation.lastMessageTimeString)
                    .font(.caption)
                    .foregroundColor(.textTertiary)

                if conversation.unreadCount > 0 {
                    Text(conversation.unreadCount > 99 ? "99+" : "\(conversation.unreadCount)")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .cornerRadius(10)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Preview

#Preview {
    List {
        ConversationRow(
            conversation: .preview1,
            currentUserId: "current_user"
        )
        ConversationRow(
            conversation: .preview2,
            currentUserId: "current_user"
        )
        ConversationRow(
            conversation: .preview3,
            currentUserId: "current_user"
        )
    }
}
