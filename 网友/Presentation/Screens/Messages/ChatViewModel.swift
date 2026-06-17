import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var messages: [ChatMessage] = []
    @Published var isLoading = false
    @Published var isSending = false

    let conversation: Conversation
    let currentUserId: String

    // MARK: - Computed Properties

    var messageGroups: [MessageGroup] {
        messages.groupedByDate()
    }

    var otherUser: ChatUser? {
        conversation.otherParticipant(currentUserId: currentUserId)
    }

    // MARK: - Init

    init(conversation: Conversation, currentUserId: String) {
        self.conversation = conversation
        self.currentUserId = currentUserId
    }

    // MARK: - Load Messages

    func loadMessages() async {
        guard !isLoading else { return }

        isLoading = true

        // TODO: Fetch from Firestore
        try? await Task.sleep(nanoseconds: 500_000_000)

        // 加载模拟消息
        if let otherUser = otherUser {
            messages = ChatMessage.previewMessages(
                conversationId: conversation.id,
                otherUserId: otherUser.id,
                currentUserId: currentUserId
            )
        }

        isLoading = false
    }

    // MARK: - Send Message

    func sendMessage(_ content: String) async {
        let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedContent.isEmpty, !isSending else { return }

        isSending = true

        // 创建新消息
        let newMessage = ChatMessage(
            id: UUID().uuidString,
            conversationId: conversation.id,
            senderId: currentUserId,
            content: trimmedContent,
            messageType: .text,
            isRead: false,
            createdAt: Date()
        )

        // 立即添加到本地（乐观更新）
        messages.append(newMessage)

        // TODO: 发送到 Firestore
        try? await Task.sleep(nanoseconds: 300_000_000)

        isSending = false
    }

    // MARK: - Mark as Read

    func markAsRead() async {
        // TODO: 更新 Firestore 中的已读状态
        for index in messages.indices {
            if !messages[index].isRead && messages[index].senderId != currentUserId {
                messages[index].isRead = true
            }
        }
    }
}
