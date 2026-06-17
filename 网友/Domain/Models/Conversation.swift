import Foundation

/// 聊天用户信息（反规范化存储）
struct ChatUser: Codable, Equatable, Hashable {
    let id: String
    let nickname: String
    let avatarURL: String?
    let ntrpLevel: Double
    var isOnline: Bool

    var ntrpDisplayString: String {
        return String(format: "%.1f", ntrpLevel)
    }
}

/// 会话
struct Conversation: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let participantIds: [String]
    var participants: [ChatUser]
    var lastMessage: ChatMessage?
    var lastMessageAt: Date
    var unreadCount: Int
    let relatedPostId: String?
    let createdAt: Date

    /// 获取对方用户信息（1对1聊天）
    func otherParticipant(currentUserId: String) -> ChatUser? {
        return participants.first { $0.id != currentUserId }
    }

    /// 最后消息时间的显示字符串
    var lastMessageTimeString: String {
        let calendar = Calendar.current
        let now = Date()

        if calendar.isDateInToday(lastMessageAt) {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            return formatter.string(from: lastMessageAt)
        } else if calendar.isDateInYesterday(lastMessageAt) {
            return "昨天"
        } else if calendar.isDate(lastMessageAt, equalTo: now, toGranularity: .weekOfYear) {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_CN")
            formatter.dateFormat = "EEEE"
            return formatter.string(from: lastMessageAt)
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM/dd"
            return formatter.string(from: lastMessageAt)
        }
    }

    /// 最后消息预览文本
    var lastMessagePreview: String {
        guard let message = lastMessage else { return "" }

        switch message.messageType {
        case .text:
            return message.content
        case .image:
            return "[图片]"
        case .matchInvite:
            return "[约球邀请]"
        case .system:
            return message.content
        }
    }
}

// MARK: - Preview Data

extension ChatUser {
    static let preview1 = ChatUser(
        id: "user_1",
        nickname: "网球爱好者",
        avatarURL: nil,
        ntrpLevel: 3.5,
        isOnline: true
    )

    static let preview2 = ChatUser(
        id: "user_2",
        nickname: "底线高手",
        avatarURL: nil,
        ntrpLevel: 4.0,
        isOnline: false
    )

    static let preview3 = ChatUser(
        id: "user_3",
        nickname: "快乐网球",
        avatarURL: nil,
        ntrpLevel: 3.0,
        isOnline: false
    )
}

extension Conversation {
    static let preview1 = Conversation(
        id: "conv_1",
        participantIds: ["current_user", "user_1"],
        participants: [ChatUser.preview1],
        lastMessage: ChatMessage(
            id: "msg_1",
            conversationId: "conv_1",
            senderId: "user_1",
            content: "好的，明天下午2点见！",
            messageType: .text,
            isRead: false,
            createdAt: Date().addingTimeInterval(-120)
        ),
        lastMessageAt: Date().addingTimeInterval(-120),
        unreadCount: 2,
        relatedPostId: nil,
        createdAt: Date().addingTimeInterval(-86400)
    )

    static let preview2 = Conversation(
        id: "conv_2",
        participantIds: ["current_user", "user_2"],
        participants: [ChatUser.preview2],
        lastMessage: ChatMessage(
            id: "msg_2",
            conversationId: "conv_2",
            senderId: "user_2",
            content: "",
            messageType: .matchInvite,
            isRead: true,
            createdAt: Date().addingTimeInterval(-86400)
        ),
        lastMessageAt: Date().addingTimeInterval(-86400),
        unreadCount: 0,
        relatedPostId: "post_1",
        createdAt: Date().addingTimeInterval(-172800)
    )

    static let preview3 = Conversation(
        id: "conv_3",
        participantIds: ["current_user", "user_3"],
        participants: [ChatUser.preview3],
        lastMessage: ChatMessage(
            id: "msg_3",
            conversationId: "conv_3",
            senderId: "current_user",
            content: "下次再约！",
            messageType: .text,
            isRead: true,
            createdAt: Date().addingTimeInterval(-259200)
        ),
        lastMessageAt: Date().addingTimeInterval(-259200),
        unreadCount: 0,
        relatedPostId: nil,
        createdAt: Date().addingTimeInterval(-432000)
    )

    static let previewList: [Conversation] = [.preview1, .preview2, .preview3]
}
