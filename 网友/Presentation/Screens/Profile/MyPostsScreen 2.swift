import SwiftUI

struct MyPostsScreen: View {
    @StateObject private var viewModel: MyPostsViewModel
    @Environment(\.dismiss) private var dismiss

    init(currentUserId: String) {
        self._viewModel = StateObject(wrappedValue: MyPostsViewModel(currentUserId: currentUserId))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab 选择器
                tabSelector

                // 内容区域
                Group {
                    if viewModel.isLoading && viewModel.isEmpty {
                        loadingView
                    } else if viewModel.isEmpty {
                        emptyView
                    } else {
                        postsList
                    }
                }
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("我的约球")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("返回") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadPosts()
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }

    // MARK: - Tab Selector

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(MyPostsViewModel.PostTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation {
                        viewModel.selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(tab.rawValue)
                            .font(.subheadline)
                            .fontWeight(viewModel.selectedTab == tab ? .semibold : .regular)
                            .foregroundColor(viewModel.selectedTab == tab ? .accentColor : .textSecondary)

                        Rectangle()
                            .fill(viewModel.selectedTab == tab ? Color.accentColor : Color.clear)
                            .frame(height: 2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
        .background(Color.backgroundSecondary)
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("加载中...")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: emptyIcon)
                .font(.system(size: 48))
                .foregroundColor(.textTertiary)

            Text(emptyTitle)
                .font(.headline)
                .foregroundColor(.textSecondary)

            Text(emptySubtitle)
                .font(.subheadline)
                .foregroundColor(.textTertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyIcon: String {
        switch viewModel.selectedTab {
        case .created: return "plus.circle"
        case .joined: return "person.badge.plus"
        case .history: return "clock"
        }
    }

    private var emptyTitle: String {
        switch viewModel.selectedTab {
        case .created: return "还没有发起过约球"
        case .joined: return "还没有参与过约球"
        case .history: return "暂无历史记录"
        }
    }

    private var emptySubtitle: String {
        switch viewModel.selectedTab {
        case .created: return "去首页发起一场约球吧"
        case .joined: return "去首页看看有没有合适的约球"
        case .history: return "完成的约球会显示在这里"
        }
    }

    // MARK: - Posts List

    private var postsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.currentPosts) { post in
                    MyPostCard(
                        post: post,
                        statusText: viewModel.statusText(for: post),
                        statusColor: viewModel.statusColor(for: post),
                        showCreator: viewModel.selectedTab == .joined,
                        onTap: {
                            // TODO: 跳转到帖子详情
                            print("查看帖子: \(post.id)")
                        }
                    )
                }
            }
            .padding()
        }
    }
}

/// 我的约球卡片
struct MyPostCard: View {
    let post: MatchPost
    let statusText: String
    let statusColor: Color
    let showCreator: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // 状态和日期
                HStack {
                    // 状态标签
                    Text(statusText)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(statusColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.1))
                        .cornerRadius(4)

                    Spacer()

                    // 日期时间
                    Text(formattedDateTime)
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                }

                // 球场名称
                Text(post.courtName)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)

                // 比赛类型和水平要求
                HStack {
                    Text(post.matchType.displayName)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)

                    Text("·")
                        .foregroundColor(.textTertiary)

                    Text("NTRP \(post.levelRangeString)")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)

                    Spacer()

                    // 人数
                    Text("\(post.spotsFilled)/\(post.spotsTotal) 人")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }

                // 发起人（仅在"我参与的"显示）
                if showCreator {
                    HStack {
                        Image(systemName: "person.circle")
                            .font(.caption)
                            .foregroundColor(.textTertiary)

                        Text(post.creatorNickname)
                            .font(.caption)
                            .foregroundColor(.textSecondary)

                        NTRPBadge(level: post.creatorNTRP, size: .small)
                    }
                }

                // 待处理请求提示
                if !post.pendingRequestIds.isEmpty && post.status == .open {
                    HStack {
                        Image(systemName: "bell.badge")
                            .font(.caption)
                            .foregroundColor(.orange)

                        Text("\(post.pendingRequestIds.count) 人待确认")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding()
            .background(Color.backgroundSecondary)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    private var formattedDateTime: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        if calendar.isDateInToday(post.playDate) {
            formatter.dateFormat = "今天 HH:mm"
        } else if calendar.isDateInTomorrow(post.playDate) {
            formatter.dateFormat = "明天 HH:mm"
        } else {
            formatter.dateFormat = "M月d日 HH:mm"
        }

        return formatter.string(from: post.startTime)
    }
}

// MARK: - Preview

#Preview {
    MyPostsScreen(currentUserId: "current_user")
}
