import SwiftUI

struct ChatView: View {
    @StateObject private var viewModel: ChatViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var inputText = ""
    @State private var showUserProfile = false

    init(conversation: Conversation, currentUserId: String) {
        _viewModel = StateObject(wrappedValue: ChatViewModel(
            conversation: conversation,
            currentUserId: currentUserId
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            // 消息列表
            messageList

            // 分隔线
            Divider()

            // 输入栏
            ChatInputBar(text: $inputText) {
                sendMessage()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                headerView
            }

            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showUserProfile = true
                    } label: {
                        Label("查看资料", systemImage: "person.circle")
                    }

                    Divider()

                    Button(role: .destructive) {
                        // TODO: 举报功能
                    } label: {
                        Label("举报", systemImage: "exclamationmark.triangle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
        }
        .task {
            await viewModel.loadMessages()
            await viewModel.markAsRead()
        }
    }

    // MARK: - Header View

    private var headerView: some View {
        Button {
            showUserProfile = true
        } label: {
            HStack(spacing: 8) {
                // 头像
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(Color.accentColor.opacity(0.2))
                        .frame(width: 32, height: 32)
                        .overlay(
                            Text(String(viewModel.otherUser?.nickname.prefix(1) ?? "?"))
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.accentColor)
                        )

                    if viewModel.otherUser?.isOnline == true {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 10, height: 10)
                            .overlay(
                                Circle()
                                    .stroke(Color.backgroundPrimary, lineWidth: 1.5)
                            )
                    }
                }

                // 昵称和在线状态
                VStack(alignment: .leading, spacing: 0) {
                    Text(viewModel.otherUser?.nickname ?? "未知用户")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)

                    Text(viewModel.otherUser?.isOnline == true ? "在线" : "离线")
                        .font(.caption2)
                        .foregroundColor(viewModel.otherUser?.isOnline == true ? .green : .textTertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 8) {
                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    }

                    ForEach(viewModel.messageGroups) { group in
                        // 日期分隔
                        DateSeparator(dateString: group.dateString)

                        // 消息
                        ForEach(group.messages) { message in
                            ChatBubble(
                                message: message,
                                isFromCurrentUser: message.isSentByCurrentUser(viewModel.currentUserId)
                            )
                            .id(message.id)
                        }
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                // 滚动到最新消息
                if let lastMessage = viewModel.messages.last {
                    withAnimation {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - Actions

    private func sendMessage() {
        let content = inputText
        inputText = ""

        Task {
            await viewModel.sendMessage(content)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ChatView(
            conversation: .preview1,
            currentUserId: "current_user"
        )
        .environmentObject(AppState.preview)
    }
}
