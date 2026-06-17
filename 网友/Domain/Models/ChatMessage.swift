import Foundation

/// 消息类型
enum MessageType: String, Codable {
    case text           // 普通文本
    case image          // 图片
    case matchInvite    // 约球邀请卡片
    case system         // 系统消息
}

/// 聊天消息
struct ChatMessage: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let conversationId: String
    let senderId: String
    var content: String
    let messageType: MessageType
    var isRead: Bool
    let createdAt: Date

    // 约球邀请相关（当 messageType == .matchInvite 时使用）
    var matchPostId: String?
    var matchPostTitle: String?

    /// 消息时间显示
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: createdAt)
    }

    /// 是否是当前用户发送的
    func isSentByCurrentUser(_ currentUserId: String) -> Bool {
        return senderId == currentUserId
    }
}

/// 消息分组（按日期）
struct MessageGroup: Identifiable {
    let id: String
    let date: Date
    var messages: [ChatMessage]

    var dateString: String {
        let calendar = Calendar.current
        let now = Date()

        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_CN")
            formatter.dateFormat = "M月d日 EEEE"
            return formatter.string(from: date)
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy年M月d日"
            return formatter.string(from: date)
        }
    }
}

// MARK: - Helper

extension Array where Element == ChatMessage {
    /// 将消息按日期分组
    func groupedByDate() -> [MessageGroup] {
        let calendar = Calendar.current

        let grouped = Dictionary(grouping: self) { message in
            calendar.startOfDay(for: message.createdAt)
        }

        return grouped.map { (date, messages) in
            MessageGroup(
                id: date.timeIntervalSince1970.description,
                date: date,
                messages: messages.sorted { $0.createdAt < $1.createdAt }
            )
        }.sorted { $0.date < $1.date }
    }
}

// MARK: - Preview Data

extension ChatMessage {
    static func previewMessages(conversationId: String, otherUserId: String, currentUserId: String) -> [ChatMessage] {
        let now = Date()
        return [
            ChatMessage(
                id: "msg_1",
                conversationId: conversationId,
                senderId: otherUserId,
                content: "你好！看到你发的约球帖了",
                messageType: .text,
                isRead: true,
                createdAt: now.addingTimeInterval(-7200)
            ),
            ChatMessage(
                id: "msg_2",
                conversationId: conversationId,
                senderId: currentUserId,
                content: "你好！对，周六下午有空吗？",
                messageType: .text,
                isRead: true,
                createdAt: now.addingTimeInterval(-7000)
            ),
            ChatMessage(
                id: "msg_3",
                conversationId: conversationId,
                senderId: otherUserId,
                content: "有空的，在朝阳公园网球中心对吧？",
                messageType: .text,
                isRead: true,
                createdAt: now.addingTimeInterval(-6800)
            ),
            ChatMessage(
                id: "msg_4",
                conversationId: conversationId,
                senderId: currentUserId,
                content: "对的，下午2点开始，打2个小时",
                messageType: .text,
                isRead: true,
                createdAt: now.addingTimeInterval(-6600)
            ),
            ChatMessage(
                id: "msg_5",
                conversationId: conversationId,
                senderId: otherUserId,
                content: "好的，明天下午2点见！",
                messageType: .text,
                isRead: false,
                createdAt: now.addingTimeInterval(-120)
            )
        ]
    }
}
