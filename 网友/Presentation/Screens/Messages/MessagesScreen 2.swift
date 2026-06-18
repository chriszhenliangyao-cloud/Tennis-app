import SwiftUI

struct MessagesScreen: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = MessagesViewModel()
    @State private var showNotifications = false
    @State private var searchText = ""

    private var currentUserId: String {
        appState.currentUser?.id ?? ""
    }

    private var filteredConversations: [Conversation] {
        if searchText.isEmpty {
            return viewModel.conversations
        }
        return viewModel.conversations.filter { conversation in
            guard let otherUser = conversation.otherParticipant(currentUserId: currentUserId) else {
                return false
            }
            return otherUser.nickname.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 搜索栏
                searchBar

                // 会话列表
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.conversations.isEmpty {
                    emptyStateView
                } else if filteredConversations.isEmpty {
                    noSearchResultsView
                } else {
                    conversationList
                }
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("消息")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    notificationButton
                }
            }
            .navigationDestination(for: Conversation.self) { conversation in
                ChatView(conversation: conversation, currentUserId: currentUserId)
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsSheet(viewModel: viewModel)
            }
        }
        .task {
            await viewModel.loadConversations()
            await viewModel.loadNotifications()
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.textTertiary)

            TextField("搜索", text: $searchText)
                .textFieldStyle(.plain)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textTertiary)
                }
            }
        }
        .padding(10)
        .background(Color.backgroundSecondary)
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Notification Button

    private var notificationButton: some View {
        Button {
            showNotifications = true
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell")
                    .font(.body)

                // 未读角标
                if viewModel.unreadNotificationCount > 0 {
                    Text(viewModel.unreadNotificationCount > 99 ? "99+" : "\(viewModel.unreadNotificationCount)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Color.red)
                        .cornerRadius(8)
                        .offset(x: 8, y: -8)
                }
            }
        }
    }

    // MARK: - Conversation List

    private var conversationList: some View {
        List {
            ForEach(filteredConversations) { conversation in
                NavigationLink(value: conversation) {
                    ConversationRow(
                        conversation: conversation,
                        currentUserId: currentUserId
                    )
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
            .onDelete { indexSet in
                // TODO: 删除会话
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.refresh()
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 60))
                .foregroundColor(.textTertiary)

            Text("暂无聊天")
                .font(.headline)
                .foregroundColor(.textPrimary)

            Text("在约球详情页点击「联系TA」\n即可开始聊天")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
    }

    // MARK: - No Search Results

    private var noSearchResultsView: some View {
        VStack(spacing: 12) {
            Spacer()

            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.textTertiary)

            Text("未找到「\(searchText)」")
                .font(.subheadline)
                .foregroundColor(.textSecondary)

            Spacer()
        }
    }
}

// MARK: - Notifications Sheet

struct NotificationsSheet: View {
    @ObservedObject var viewModel: MessagesViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if viewModel.notifications.isEmpty {
                    ContentUnavailableView(
                        "暂无通知",
                        systemImage: "bell.slash",
                        description: Text("约球相关的通知会显示在这里")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.notifications) { notification in
                        NotificationRow(notification: notification)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("通知")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }

                if !viewModel.notifications.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("全部已读") {
                            viewModel.markAllNotificationsAsRead()
                        }
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Notification Model

struct AppNotification: Identifiable {
    let id: String
    let type: NotificationType
    let title: String
    let message: String
    let relatedPostId: String?
    let createdAt: Date
    var isRead: Bool

    enum NotificationType {
        case matchRequest       // Someone wants to join your post
        case requestAccepted    // Your join request was accepted
        case requestRejected    // Your join request was rejected
        case matchReminder      // Upcoming match reminder
        case matchCompleted     // Match completed, record score
        case ratingUpdate       // Your rating has changed
        case system             // System notification
    }
}

// MARK: - Notification Row

struct NotificationRow: View {
    let notification: AppNotification

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            Image(systemName: iconName)
                .font(.title3)
                .foregroundColor(iconColor)
                .frame(width: 40, height: 40)
                .background(iconColor.opacity(0.1))
                .cornerRadius(20)

            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.subheadline)
                    .fontWeight(notification.isRead ? .regular : .semibold)
                    .foregroundColor(.textPrimary)

                Text(notification.message)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .lineLimit(2)

                Text(timeAgo)
                    .font(.caption2)
                    .foregroundColor(.textTertiary)
            }

            Spacer()

            // Unread indicator
            if !notification.isRead {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, 4)
    }

    private var iconName: String {
        switch notification.type {
        case .matchRequest: return "person.badge.plus"
        case .requestAccepted: return "checkmark.circle"
        case .requestRejected: return "xmark.circle"
        case .matchReminder: return "bell"
        case .matchCompleted: return "flag.checkered"
        case .ratingUpdate: return "chart.line.uptrend.xyaxis"
        case .system: return "info.circle"
        }
    }

    private var iconColor: Color {
        switch notification.type {
        case .matchRequest: return .blue
        case .requestAccepted: return .green
        case .requestRejected: return .red
        case .matchReminder: return .orange
        case .matchCompleted: return .purple
        case .ratingUpdate: return .accentColor
        case .system: return .gray
        }
    }

    private var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: notification.createdAt, relativeTo: Date())
    }
}

// MARK: - View Model

@MainActor
class MessagesViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var conversations: [Conversation] = []
    @Published var notifications: [AppNotification] = []
    @Published var isLoading = false

    // MARK: - Computed Properties

    var unreadNotificationCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    var totalUnreadConversationCount: Int {
        conversations.reduce(0) { $0 + $1.unreadCount }
    }

    // MARK: - Load Methods

    func loadConversations() async {
        isLoading = true

        // TODO: Fetch from Firestore
        try? await Task.sleep(nanoseconds: 500_000_000)

        conversations = Conversation.previewList

        isLoading = false
    }

    func loadNotifications() async {
        // TODO: Fetch from Firestore
        try? await Task.sleep(nanoseconds: 300_000_000)

        notifications = [
            AppNotification(
                id: "1",
                type: .matchRequest,
                title: "新的参加请求",
                message: "\"底线高手\" 想要参加你发起的约球",
                relatedPostId: "post_1",
                createdAt: Date().addingTimeInterval(-3600),
                isRead: false
            ),
            AppNotification(
                id: "2",
                type: .requestAccepted,
                title: "请求已通过",
                message: "你的参加请求已被接受，明天下午2点朝阳公园见！",
                relatedPostId: "post_2",
                createdAt: Date().addingTimeInterval(-7200),
                isRead: false
            ),
            AppNotification(
                id: "3",
                type: .matchReminder,
                title: "比赛提醒",
                message: "你有一场比赛将在2小时后开始",
                relatedPostId: "post_3",
                createdAt: Date().addingTimeInterval(-86400),
                isRead: true
            ),
            AppNotification(
                id: "4",
                type: .ratingUpdate,
                title: "水平分数更新",
                message: "恭喜！你的ELO分数上升了25分",
                relatedPostId: nil,
                createdAt: Date().addingTimeInterval(-172800),
                isRead: true
            )
        ]
    }

    func refresh() async {
        await loadConversations()
        await loadNotifications()
    }

    func markAllNotificationsAsRead() {
        for index in notifications.indices {
            notifications[index].isRead = true
        }
        // TODO: Update in Firestore
    }
}

// MARK: - Preview

#Preview {
    MessagesScreen()
        .environmentObject(AppState.preview)
}
