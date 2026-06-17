import SwiftUI

struct ChatBubble: View {
    let message: ChatMessage
    let isFromCurrentUser: Bool
    let showTime: Bool

    init(message: ChatMessage, isFromCurrentUser: Bool, showTime: Bool = true) {
        self.message = message
        self.isFromCurrentUser = isFromCurrentUser
        self.showTime = showTime
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isFromCurrentUser {
                Spacer(minLength: 60)
            }

            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                // 消息内容
                messageContent

                // 时间
                if showTime {
                    Text(message.timeString)
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                }
            }

            if !isFromCurrentUser {
                Spacer(minLength: 60)
            }
        }
    }

    @ViewBuilder
    private var messageContent: some View {
        switch message.messageType {
        case .text:
            textBubble
        case .image:
            imageBubble
        case .matchInvite:
            matchInviteBubble
        case .system:
            systemMessage
        }
    }

    // MARK: - Text Bubble

    private var textBubble: some View {
        Text(message.content)
            .font(.subheadline)
            .foregroundColor(isFromCurrentUser ? .white : .textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(isFromCurrentUser ? Color.accentColor : Color.backgroundSecondary)
            )
    }

    // MARK: - Image Bubble

    private var imageBubble: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.gray.opacity(0.3))
            .frame(width: 200, height: 150)
            .overlay(
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundColor(.gray)
            )
    }

    // MARK: - Match Invite Bubble

    private var matchInviteBubble: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "tennisball.fill")
                    .foregroundColor(.accentColor)
                Text("约球邀请")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.accentColor)
            }

            if let title = message.matchPostTitle {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
            }

            Text("点击查看详情")
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.backgroundSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.accentColor.opacity(0.3), lineWidth: 1)
                )
        )
    }

    // MARK: - System Message

    private var systemMessage: some View {
        Text(message.content)
            .font(.caption)
            .foregroundColor(.textTertiary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color.gray.opacity(0.1))
            )
    }
}

// MARK: - Date Separator

struct DateSeparator: View {
    let dateString: String

    var body: some View {
        HStack {
            line
            Text(dateString)
                .font(.caption)
                .foregroundColor(.textTertiary)
                .padding(.horizontal, 12)
            line
        }
        .padding(.vertical, 8)
    }

    private var line: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.2))
            .frame(height: 0.5)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 12) {
            DateSeparator(dateString: "今天")

            ChatBubble(
                message: ChatMessage(
                    id: "1",
                    conversationId: "conv_1",
                    senderId: "other",
                    content: "你好！看到你发的约球帖了",
                    messageType: .text,
                    isRead: true,
                    createdAt: Date()
                ),
                isFromCurrentUser: false
            )

            ChatBubble(
                message: ChatMessage(
                    id: "2",
                    conversationId: "conv_1",
                    senderId: "current",
                    content: "你好！对，周六下午有空吗？",
                    messageType: .text,
                    isRead: true,
                    createdAt: Date()
                ),
                isFromCurrentUser: true
            )

            ChatBubble(
                message: ChatMessage(
                    id: "3",
                    conversationId: "conv_1",
                    senderId: "other",
                    content: "",
                    messageType: .matchInvite,
                    isRead: true,
                    createdAt: Date(),
                    matchPostId: "post_1",
                    matchPostTitle: "周六下午单打 · 朝阳公园"
                ),
                isFromCurrentUser: false
            )

            ChatBubble(
                message: ChatMessage(
                    id: "4",
                    conversationId: "conv_1",
                    senderId: "system",
                    content: "你们已成为好友，开始聊天吧",
                    messageType: .system,
                    isRead: true,
                    createdAt: Date()
                ),
                isFromCurrentUser: false
            )
        }
        .padding()
    }
}
